# Atlas configuration for Drizzle + PostgreSQL
# https://atlasgo.io/guides/orms/drizzle
#
# This config uses Drizzle's schema export as the source of truth for Atlas.
# Atlas manages migrations (generation + application), Drizzle manages the ORM.

data "external_schema" "drizzle" {
  program = [
    "bun",
    "x",
    "drizzle-kit",
    "export"
  ]
}

env "local" {
  dev = "docker://postgres/16/dev?search_path=public"
  src = data.external_schema.drizzle.url
  migration {
    dir = "file://migrations"
  }
}

env "deploy" {
  src = data.external_schema.drizzle.url
  migration {
    dir = "file://migrations"
  }
}
