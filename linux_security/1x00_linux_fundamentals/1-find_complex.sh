#!/bin/bash
find / -type f -mtime -1 -size +1M ! -name "*.gz"
