output "values_file" {
  description = "Path to the rendered values."
  value       = local_file.values.filename
}

output "content" {
  description = "The rendered values, for passing straight to a Distr deployment or a Helm release."
  value       = local_file.values.content
}
