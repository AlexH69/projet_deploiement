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
if [ "$FRAMEWORK" = "angular" ]; then
  TEMPLATE="angular"
elif [ "$FRAMEWORK" = "symfony" ]; then
  TEMPLATE="symfony"
elif [ "$FRAMEWORK" = "react" ]; then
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



#dans le cas où template = angular et que package.json n'est pas à la racine du projet
if [ "$TEMPLATE" = "php-apache" ]; then
  DOSSIER_BUILD=/tmp/$PROJET
elif [ "$TEMPLATE" = "symfony" ]; then
  FICHIER=$(find /tmp/$PROJET -name composer.json | head -1)
  DOSSIER_BUILD=$(dirname $FICHIER)
else
  FICHIER=$(find /tmp/$PROJET -name package.json | head -1)
  DOSSIER_BUILD=$(dirname $FICHIER)
fi

echo "dossier du build : $DOSSIER_BUILD"
cd $DOSSIER_BUILD






cp $DOSSIER/templates/$TEMPLATE.Dockerfile Dockerfile


# cas exceptionnel si le template utilisé est node
if [ "$TEMPLATE" = "node-static" ]; then
  cp "$DOSSIER/templates/nginx.conf" nginx.conf
fi




VERSIONS="$VERSION 7.2 8.2 8.3 8.4"
REUSSI=0
for V in $VERSIONS; do
  echo "tentative avec la version : $V"
  if docker build --build-arg VERSION="$V" -t "$PROJET:latest" .; then
    REUSSI=1
    break
  fi
done

  if [ "$REUSSI" -eq 0 ]; then
    echo "version incompatible"
    exit 1 
  fi


echo "image créée : $PROJET:latest"
echo "test : docker run -d -p 8080:80 --name $PROJET $PROJET:latest"