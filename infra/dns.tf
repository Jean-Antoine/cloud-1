resource "aws_route53_zone" "main" {
  name = "jeada-si.fr"
}

resource "aws_route53_record" "cloud1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "cloud-1.jeada-si.fr"
  type    = "A"
  ttl     = 300
  records = [aws_instance.main.public_ip]
}

resource "aws_route53_record" "cloud1_test" {
  count   = var.enable_test_instance ? 1 : 0
  zone_id = aws_route53_zone.main.zone_id
  name    = "cloud-1-test.jeada-si.fr"
  type    = "A"
  ttl     = 300
  records = [aws_instance.test[0].public_ip]
  # Take over the record created by hand in the console
  allow_overwrite = true
}
