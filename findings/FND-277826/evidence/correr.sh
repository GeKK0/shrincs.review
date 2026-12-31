#!/bin/bash
# Corre um binário no simulador de uma configuração. Uso: correr.sh <tb> <bin> <ciclos_max>
set -euo pipefail
"$1" --bin "$2" --cycles "$3"
