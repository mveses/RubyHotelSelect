### What the application does
- Fetches hotel data in cities using openstreetmap.org data
- Stores hotel data locally
- Allows to search through simple hotel data locally

### What's inside docker compose?

#### Openstreetmap/Nominatim service, that runs locally
To avoid unfair usage of public openstreetmap/nominatim API, local service is started on a random free port.
It is an open source nominatim app that loads all data for Latvia, so the service can be called locally.


- Original project URL: https://nominatim.org/release-docs/latest/api/Overview/
- Example call for hotels on public API: https://nominatim.openstreetmap.org/ui/search.html?q=Hotels%20in%20sigulda

Booting up service for the first time may take up to 30 minutes, please be patient. You can watch the progress by looking
at the logs by running `docker compose logs -f nominatim` command

After the service is ready, verify it's working:
```bash
./verify-nominatim.sh
```

This will test the API and automatically apply any required configuration if needed.

#### App was created using
```bash
rails new . --api
```

#### To start rails server, on the host system run
```bash
./run.sh
```

#### To connect to running web container
```bash
./connect.sh
```

#### Inside the container - DB setup
```bash
bundle exec rake db:create
```

For development environment, run migrations
```bash
bundle exec rake db:migrate
```

#### Run tests
```bash
bundle exec rspec
```

#### Notes

* rails is set to port 3300 in development environment, so the api endpoint will be located at `http://localhost:3300/api/search`
* If you are familiar with docker compose, feel free to ignore helper commands

---
version: 2024-04-23


