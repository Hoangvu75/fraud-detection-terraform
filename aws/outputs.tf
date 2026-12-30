output "kafka_brokers" {
  description = "Plaintext bootstrap brokers of the payments cluster"
  value       = aws_msk_cluster.payments.bootstrap_brokers
}

output "airflow_page" {
  description = "Address of the Airflow web server"
  value       = aws_cloudformation_stack.airflow.outputs["Page"]
}

output "cluster_name" {
  description = "Name of the Kubernetes cluster"
  value       = aws_eks_cluster.this.name
}

output "database_address" {
  description = "Hostname of the MLflow database"
  value       = aws_db_instance.mlflow.address
}
