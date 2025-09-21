# API Gateway HTTP API
resource "aws_apigatewayv2_api" "http_api" {
  name          = "${var.env}-http-api"
  protocol_type = "HTTP"
}

# Integration: simple HTTP integration to ALB DNS name
resource "aws_apigatewayv2_integration" "alb_integration" {
  api_id = aws_apigatewayv2_api.http_api.id
  integration_type = "HTTP_PROXY"
  integration_uri = "http://${aws_lb.app_alb.dns_name}"
  integration_method = "ANY"
  payload_format_version = "1.0"
}

# Routes
resource "aws_apigatewayv2_route" "route_api_v1_users" {
  api_id = aws_apigatewayv2_api.http_api.id
  route_key = "ANY /api/v1/{proxy+}"
  target = "integrations/${aws_apigatewayv2_integration.alb_integration.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id = aws_apigatewayv2_api.http_api.id
  name = "$default"
  auto_deploy = true
}

# Optionally: custom domain and mapping (not shown). You can set DNS CNAME from your host to the API's endpoint,
# or create a custom domain and map it to the API. In this design the API forwards requests to the ALB, and ALB routes by Host header.
