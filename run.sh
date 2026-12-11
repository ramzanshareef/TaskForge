#!/usr/bin/env bash
cd "$(dirname "$0")" || exit 1
dotnet watch --project TaskForge.API --launch-profile https
