#!/usr/bin/env bash
# Prints nothing when the layers are clean (R10, R6, R38, R41).

# package:http only in core/api and repositories.
grep -rl "package:http" lib/ | grep -v -e "lib/core/api/" -e "_repository.dart$"

# No Flutter widgets in models, repositories or the API layer.
grep -rl "package:flutter/material" lib/ | grep -e "_model.dart$" -e "_repository.dart$" -e "lib/core/api/"

# No silent catch-all, no print.
grep -rn "catch (e) {}" lib/
grep -rnw "print(" lib/

# fromEnvironment only in env.dart.
grep -rl "fromEnvironment" lib/ | grep -v "lib/core/env.dart$"

# Only main.dart names an Http… repository class.
grep -rlE "Http[A-Z][A-Za-z]*Repository\(" lib/ | grep -v -e "lib/main.dart$" -e "/http_[a-z_]*_repository.dart$"

exit 0
