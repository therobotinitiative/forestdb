# ForestDB
Forest Database - Highly modifiable Postgres docker container

## Before you start
Change the content of file pg_master_password! It contains password
used for master user.

## Overwriting default values
Default values can be easily overwriten by creating file:

host.port - Port number to expose
image.name - Container image name
network.name - Name of the docker network
container.name - Name of the running container
storage.dir - Host storage path to bind to /var/lib/postgres
VERSION - Version of the docker image

## Creating database and user
Master user is created, but extra databases and their users
can be easily created by placing file to secrets/[database].secret
containing the user password. Database named [database] with user
[database] is automatically created.