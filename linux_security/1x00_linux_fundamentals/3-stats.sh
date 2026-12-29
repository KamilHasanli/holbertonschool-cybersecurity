#!/bin/bash
ls -la "$1" | awk '{print $3}' | grep -v '^$' | sort | uniq -c | sort -nr | head -n 1
