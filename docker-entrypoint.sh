#!/bin/bash
set -e

# Remove um possível PID file antigo
rm -f /rails/tmp/pids/server.pid

# Esperar o banco de dados estar pronto (apenas se DATABASE_HOST estiver definido)
if [ -n "$DATABASE_HOST" ] && [ "$DATABASE_HOST" != "localhost" ]; then
  echo "Aguardando PostgreSQL em $DATABASE_HOST..."
  until pg_isready -h "$DATABASE_HOST" -U "$DATABASE_USER" 2>/dev/null; do
    echo "PostgreSQL não está pronto ainda. Aguardando..."
    sleep 2
  done
  echo "PostgreSQL está pronto!"
fi

# Executar o comando passado
exec "$@"

