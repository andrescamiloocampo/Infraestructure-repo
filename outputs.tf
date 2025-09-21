output "alb_dns" {
  value = aws_lb.app_alb.dns_name
}
output "rds_endpoint" {
  value = aws_db_instance.rds.address
}
output "api_gateway_url" {
  value = aws_apigatewayv2_api.http_api.api_endpoint
}
