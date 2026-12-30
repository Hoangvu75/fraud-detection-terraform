output "kafka_brokers" {
  description = "Plaintext bootstrap brokers of the payments cluster"
  value       = aws_msk_cluster.payments.bootstrap_brokers
}

output "cluster_name" {
  description = "Name of the Kubernetes cluster"
  value       = aws_eks_cluster.this.name
}
