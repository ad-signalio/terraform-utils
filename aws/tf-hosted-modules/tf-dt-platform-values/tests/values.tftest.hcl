variables {
  outputs_file             = "./tests/outputs.json"
  output_file              = "./tests/.rendered.yaml"
  domain                   = "snicket.example.com"
  region                   = "eu-west-2"
  owning_user_email        = "admin@example.com"
  owning_user_organisation = "Example"
}

run "defaults" {
  command = plan

  assert {
    condition     = yamldecode(output.content).s3.region == "eu-west-2" && yamldecode(output.content).postgres.passwordSecret.name == "fixture-pg"
    error_message = "Region and the Kubernetes Secret name should reach the values."
  }

  assert {
    condition     = length(setintersection(keys(yamldecode(output.content)), ["licenseToken", "materialProcessingCount", "smtp"])) == 0
    error_message = "Optional blocks should be absent unless asked for."
  }

  assert {
    condition     = !can(yamldecode(output.content).image.tag)
    error_message = "With no image_tag the chart's own version should apply."
  }
}

run "options" {
  command = plan

  variables {
    licence_name             = "Acme Prod"
    materials_at_once        = 8
    image_tag                = "5.0"
    honeybadger_enabled      = false
    monitoring_enabled       = false
    owning_user_organisation = "Acme \"Films\": UK"
  }

  assert {
    condition     = yamldecode(output.content).licenseToken == "{{ index .LicenseKeys \"Acme Prod\" }}"
    error_message = "licenseToken should reference the licence by name."
  }

  assert {
    condition     = yamldecode(output.content).materialProcessingCount == "default=8"
    error_message = "materials_at_once should set materialProcessingCount."
  }

  assert {
    condition     = yamldecode(output.content).image.tag == "5.0"
    error_message = "A numeric-looking tag should stay a string."
  }

  assert {
    condition     = yamldecode(output.content).honeybadger.environment == ""
    error_message = "honeybadger_enabled = false should leave the environment empty."
  }

  assert {
    condition     = yamldecode(output.content).owningUser.organisationName == "Acme \"Films\": UK"
    error_message = "Quotes in names should survive."
  }
}

run "monitoring_off" {
  command = plan

  variables {
    monitoring_enabled = false
  }

  assert {
    condition     = yamldecode(output.content).monitoring.enabled == false && !can(yamldecode(output.content).loki)
    error_message = "monitoring_enabled = false should turn monitoring and logging off."
  }
}

run "token_instead_of_name_is_refused" {
  command = plan

  variables {
    licence_name = "{{ .LicenseKeys.ACME_PROD }}"
  }

  expect_failures = [var.licence_name]
}
