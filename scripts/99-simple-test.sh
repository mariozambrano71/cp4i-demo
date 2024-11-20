#!/bin/sh
if [[ -f artifacts/cp4i-es-demo-topic.yaml ]] && [[ -s artifacts/cp4i-es-demo-topic.yaml ]]; then
        echo "File exists and larger than zero."
else
        echo "File does not exists or has zero bytes."
fi