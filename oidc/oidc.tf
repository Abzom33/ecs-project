resource "aws_iam_openid_connect_provider" "default" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com",
  ]

}




resource "aws_iam_role" "oidc_role" {

  name = "oidc_role"
  lifecycle {
    create_before_destroy = true
  }
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal : {
          "Federated" : "arn:aws:iam::205930647725:oidc-provider/token.actions.githubusercontent.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity",
        Condition : {
          "StringLike" : {
            "token.actions.githubusercontent.com:sub" : "repo:Abzom33@156528751/ecs-project@1475695632:ref:refs/heads/main"
            "token.actions.githubusercontent.com:aud" : "sts.amazonaws.com",
          }
        }

      }
    ]





    }








  )
}


resource "aws_iam_role_policy_attachment" "attach-oidc-permission" {

  lifecycle {
    create_before_destroy = true
  }

  for_each = toset([
    "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy",
    "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess",
    "arn:aws:iam::aws:policy/AmazonRoute53DomainsFullAccess",
    "arn:aws:iam::aws:policy/AWSCertificateManagerFullAccess",
    "arn:aws:iam::aws:policy/AmazonS3FullAccess",
    "arn:aws:iam::aws:policy/AmazonECS_FullAccess",
    "arn:aws:iam::aws:policy/IAMFullAccess",
    "arn:aws:iam::aws:policy/AmazonVPCFullAccess",
    "arn:aws:iam::aws:policy/AmazonRoute53FullAccess",
    "arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess"







  ])
  role       = aws_iam_role.oidc_role.name
  policy_arn = each.value
}
