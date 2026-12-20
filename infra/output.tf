
output "target_aws_account_id" {
  value = data.aws_caller_identity.current.account_id
}

output "target_aws_arn" {
  value = data.aws_caller_identity.current.arn
}