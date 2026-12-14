#!/bin/sh
set -eu
for test in test workshop_test course_test integration_test; do
  timeout 120 godot --headless -s "$test.gd"
done
