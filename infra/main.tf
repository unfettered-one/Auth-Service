locals {
  lambda_zip_path = var.lambda_zip_path != "" ? var.lambda_zip_path : "${var.service_name}-package.zip"
}

module "auth_service" {
  source = "github.com/unfettered-one/Infra//core?ref=v1.2.0"

  service_name = var.service_name
  stage        = var.stage
  region       = var.region

  use_container = var.use_container
  use_zip       = var.use_zip
  use_ecr       = false

  lambda_image_uri = var.lambda_image_uri
  lambda_zip_path  = local.lambda_zip_path
  lambda_runtime   = var.lambda_runtime
  lambda_handler   = "auth_service.main.mangum_handler"

  lambda_execution_policy_arn = aws_iam_policy.lambda_dynamodb_policy.arn
  environment_variables = {
    USER_JSON_RECORD     = "data/user_records.json"
    USER_DYNAMO_TABLE    = "${var.service_name}-user-records-${var.stage}"
    REVOKED_TOKENS_TABLE = "${var.service_name}-revoked-tokens-${var.stage}"
    ENVIRONMENT          = var.stage
    JWT_SECRET_KEY       = data.aws_ssm_parameter.jwt_secret.value
  }

  create_http_api = false
  dynamodb_tables = {
    "${var.service_name}-user-records-${var.stage}" = {
      gsi           = "email-index"
      new_attribute = "email"
    }
    "${var.service_name}-revoked-tokens-${var.stage}" = {}
  }
}
