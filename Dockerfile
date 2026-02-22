FROM postgres:16-alpine

# Копирование SQL файлов из ./initSQL/ в директорию инициализации
COPY ./initSQL/*.sql /docker-entrypoint-initdb.d/

#  testSQL в контейнер 
COPY ./testSQL /testSQL/
