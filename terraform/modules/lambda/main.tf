# =============================================================================
# LAMBDA MODULE
# =============================================================================
# Production-ready VPC-enabled Lambda function for background tasks
# =============================================================================

# -----------------------------------------------------------------------------
# SECURITY GROUP
# -----------------------------------------------------------------------------

resource "aws_security_group" "lambda" {
  name        = "${var.name_prefix}-lambda-sg"
  description = "Security group for Lambda function"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-lambda-sg"
  })
}

# -----------------------------------------------------------------------------
# LAMBDA FUNCTION
# -----------------------------------------------------------------------------

# Create placeholder deployment package
data "archive_file" "lambda_placeholder" {
  type        = "zip"
  output_path = "${path.module}/lambda_placeholder.zip"

  source {
    content  = <<-EOT
import json
import boto3
import logging
import os

# Configure logging
logger = logging.getLogger()
logger.setLevel(os.environ.get('LOG_LEVEL', 'INFO'))

s3_client = boto3.client('s3')

def lambda_handler(event, context):
    """
    Process files from S3 and store metadata.
    
    This Lambda function:
    1. Reads file from S3
    2. Processes metadata
    3. Stores result back to S3
    """
    logger.info(f"Event received: {json.dumps(event)}")
    
    try:
        # Get bucket and object info from event
        bucket = event['Records'][0]['s3']['bucket']['name']
        key = event['Records'][0]['s3']['object']['key']
        
        # Read file from S3
        response = s3_client.get_object(Bucket=bucket, Key=key)
        file_content = response['Body'].read()
        
        # Process metadata
        metadata = {
            'bucket': bucket,
            'key': key,
            'size': response['ContentLength'],
            'content_type': response.get('ContentType', 'unknown'),
            'last_modified': str(response['LastModified']),
            'processed_at': str(context.get_remaining_time_in_millis())
        }
        
        # Store metadata
        metadata_key = f"metadata/{key}.json"
        s3_client.put_object(
            Bucket=os.environ.get('S3_BUCKET', bucket),
            Key=metadata_key,
            Body=json.dumps(metadata),
            ContentType='application/json'
        )
        
        logger.info(f"Successfully processed file: {key}")
        
        return {
            'statusCode': 200,
            'body': json.dumps({
                'message': 'File processed successfully',
                'metadata_key': metadata_key
            })
        }
        
    except Exception as e:
        logger.error(f"Error processing file: {str(e)}")
        raise e
EOT
    filename = "handler.py"
  }
}

resource "aws_lambda_function" "main" {
  function_name = var.function_name
  description   = var.description
  role          = var.role_arn
  handler       = var.handler
  runtime       = var.runtime
  timeout       = var.timeout
  memory_size   = var.memory_size

  filename         = data.archive_file.lambda_placeholder.output_path
  source_code_hash = data.archive_file.lambda_placeholder.output_base64sha256

  # VPC configuration
  vpc_config {
    subnet_ids         = var.subnet_ids
    security_group_ids = [aws_security_group.lambda.id]
  }

  # Environment variables
  environment {
    variables = var.environment_variables
  }

  # Encryption
  kms_key_arn = var.kms_key_arn

  # Tracing
  tracing_config {
    mode = "Active"
  }

  # Reserved concurrency (optional)
  reserved_concurrent_executions = var.reserved_concurrency

  tags = merge(var.tags, {
    Name = var.function_name
  })

  depends_on = [aws_cloudwatch_log_group.lambda]
}

# -----------------------------------------------------------------------------
# CLOUDWATCH LOG GROUP
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_log_group" "lambda" {
  name              = "/aws/lambda/${var.function_name}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.kms_key_arn

  tags = var.tags
}

# -----------------------------------------------------------------------------
# LAMBDA PERMISSION FOR S3
# -----------------------------------------------------------------------------

resource "aws_lambda_permission" "s3" {
  count = var.enable_s3_trigger ? 1 : 0

  statement_id  = "AllowS3Invocation"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.main.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = var.s3_trigger_bucket_arn
}

# -----------------------------------------------------------------------------
# CLOUDWATCH ALARMS
# -----------------------------------------------------------------------------

resource "aws_cloudwatch_metric_alarm" "errors" {
  alarm_name          = "${var.function_name}-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 5
  alarm_description   = "Lambda function errors exceed threshold"

  dimensions = {
    FunctionName = aws_lambda_function.main.function_name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "duration" {
  alarm_name          = "${var.function_name}-duration"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Duration"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Average"
  threshold           = var.timeout * 1000 * 0.8  # 80% of timeout
  alarm_description   = "Lambda function duration approaching timeout"

  dimensions = {
    FunctionName = aws_lambda_function.main.function_name
  }

  tags = var.tags
}

resource "aws_cloudwatch_metric_alarm" "throttles" {
  alarm_name          = "${var.function_name}-throttles"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "Throttles"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Lambda function is being throttled"

  dimensions = {
    FunctionName = aws_lambda_function.main.function_name
  }

  tags = var.tags
}
