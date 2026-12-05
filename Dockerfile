FROM ruby:4.0-slim-trixie AS base

RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential libpq-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY Gemfile pghero.gemspec ./
COPY lib/pghero/version.rb lib/pghero/version.rb

FROM base AS test

RUN apt-get update \
    && apt-get install -y --no-install-recommends git libyaml-dev \
    && rm -rf /var/lib/apt/lists/*

ENV BUNDLE_GEMFILE=/app/gemfiles/activerecord82.gemfile
COPY gemfiles/activerecord82.gemfile gemfiles/activerecord82.gemfile
RUN bundle install

COPY . .

FROM base AS dashboard

ENV BUNDLE_GEMFILE=/app/docker/Gemfile
COPY docker/Gemfile docker/Gemfile
RUN bundle install

COPY . .
