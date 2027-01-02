#!/bin/bash
find "$1" -type f -maxdepth 1 -name "*.log" -print0 | xargs -0 -I {} mv "{}" "{}.old"
