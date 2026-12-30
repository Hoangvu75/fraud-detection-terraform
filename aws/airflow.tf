# Airflow starts the training jobs. Its page is public so a browser on this computer can open it.
# Through CloudFormation, because aws_mwaa_environment (provider 6.75) crashes on an environment without LastUpdate,
# which the emulator leaves out until the first update.
resource "aws_cloudformation_stack" "airflow" {
  name = "fraud-airflow"

  template_body = jsonencode({
    Resources = {
      Environment = {
        Type = "AWS::MWAA::Environment"
        Properties = {
          Name                = "fraud"
          AirflowVersion      = "3.3.1"
          EnvironmentClass    = "mw1.micro"
          ExecutionRoleArn    = aws_iam_role.airflow.arn
          SourceBucketArn     = aws_s3_bucket.this["fraud-airflow"].arn
          DagS3Path           = "dags/"
          MaxWorkers          = 1
          WebserverAccessMode = "PUBLIC_ONLY"
          NetworkConfiguration = {
            SecurityGroupIds = [aws_security_group.this.id]
            SubnetIds        = [for subnet in aws_subnet.private : subnet.id]
          }
        }
      }
    }
    Outputs = { Page = { Value = { "Fn::GetAtt" = ["Environment", "WebserverUrl"] } } }
  })

  # Versioning has to be on before Airflow will accept the bucket
  depends_on = [
    aws_s3_bucket_versioning.this,
    aws_iam_role_policy.airflow,
  ]
}
