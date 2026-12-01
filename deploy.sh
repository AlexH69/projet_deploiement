#!/bin/bash
set -euo pipefail

CONFIG=${1:-config.json}
DOSSIER=$(pwd)

PROJET=$(jq -r '.projectName' "$CONFIG")
REPO=$(jq -r '.repositoryUrl' "$CONFIG")
RUNTIME=$(jq -r '.runtime.name' "$CONFIG")
VERSION=$(jq -r '.runtime.version' "$CONFIG")
FRAMEWORK=$(jq -r '.framework.name' "$CONFIG")

echo "projet : $PROJET"
echo "framework : $FRAMEWORK"

# choix template
if [ "$FRAMEWORK" = "react" ]; then
  TEMPLATE="node-static"
elif [ "$FRAMEWORK" = "none" ] && [ "$RUNTIME" = "php" ]; then
  TEMPLATE="php-apache"
else
  echo "Framework ou runtime non supporté"
  exit 1 
fi



rm -rf /tmp/$PROJET
git clone $REPO /tmp/$PROJET
cd /tmp/$PROJET



cp $DOSSIER/templates/$TEMPLATE.Dockerfile Dockerfile



if [ "$TEMPLATE" = "node-static" ]; then
  cp "$DOSSIER/templates/nginx.conf" nginx.conf
fi



docker build --build-arg VERSION="$VERSION" -t "$PROJET:latest" .
echo "image créée : $PROJET:latest"
echo "test : docker run -d -p 8080:80 --name $PROJET $PROJET:latest"