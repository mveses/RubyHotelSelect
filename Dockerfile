FROM ruby:3.3.0-alpine

RUN apk add --update --virtual runtime-dependencies \
  build-base \
  git \
  libpq-dev  \
  gcompat \
  tzdata \
  bash \
  cronie \
  && rm -rf /var/cache/apk/*

EXPOSE 3300

WORKDIR /app

COPY . /app

COPY config/crontab /etc/crontabs/root
RUN chmod 600 /etc/crontabs/root

RUN gem install bundler

RUN bundle install
