mock_provider "helm" {}

variables {
  enabled               = true
  cluster_name          = "test-cluster"
  secret_store_role_arn = "arn:aws:iam::123456789012:role/test"
  api_secret_name       = "test-api"
  user_secret_name      = "test-user"
  rds_pg_secret_name    = "test-rds-pg"
}

run "default_chart_renders_without_redis" {
  command = plan

  assert {
    condition     = !contains(keys(yamldecode(helm_release.secrets_configuration[0].values[0])), "redis")
    error_message = "The chart values should carry no redis key."
  }

  assert {
    condition     = !contains(keys(output.k8s_secret_names), "redis")
    error_message = "k8s_secret_names should not name a Redis Secret."
  }
}

run "chart_with_redis_is_refused" {
  command = plan

  variables {
    chart_version = "0.3.0"
  }

  expect_failures = [helm_release.secrets_configuration]
}

run "toggles_default_on_and_are_always_passed" {
  command = plan

  assert {
    condition     = yamldecode(helm_release.secrets_configuration[0].values[0]).docker.enabled == true
    error_message = "docker.enabled should be passed as true by default."
  }

  assert {
    condition     = yamldecode(helm_release.secrets_configuration[0].values[0]).honeybadger.enabled == true
    error_message = "honeybadger.enabled should be passed as true by default."
  }

  assert {
    condition     = output.k8s_secret_names.docker == "dockerconfig" && output.k8s_secret_names.honeybadger == "honeybadger-api-key"
    error_message = "k8s_secret_names should name both Secrets by default."
  }
}

run "toggles_off_on_new_chart" {
  command = plan

  variables {
    chart_version       = "0.6.0"
    docker_enabled      = false
    honeybadger_enabled = false
  }

  assert {
    condition     = yamldecode(helm_release.secrets_configuration[0].values[0]).docker.enabled == false
    error_message = "docker.enabled should be passed as false."
  }

  assert {
    condition     = yamldecode(helm_release.secrets_configuration[0].values[0]).honeybadger.enabled == false
    error_message = "honeybadger.enabled should be passed as false."
  }

  assert {
    condition     = output.k8s_secret_names.docker == null && output.k8s_secret_names.honeybadger == null
    error_message = "k8s_secret_names should not name Secrets that are not created."
  }
}

run "docker_off_on_old_chart_is_refused" {
  command = plan

  variables {
    docker_enabled = false
  }

  expect_failures = [helm_release.secrets_configuration]
}

run "docker_off_on_0_5_0_is_allowed" {
  command = plan

  variables {
    chart_version  = "0.5.0"
    docker_enabled = false
  }
}

run "honeybadger_off_on_0_5_0_is_refused" {
  command = plan

  variables {
    chart_version       = "0.5.0"
    honeybadger_enabled = false
  }

  expect_failures = [helm_release.secrets_configuration]
}
