# Dynomite

[![Gem Version](https://badge.fury.io/rb/dynomite.svg)](http://badge.fury.io/rb/dynomite)

[![BoltOps Badge](https://img.boltops.com/boltops/badges/boltops-badge.png)](https://www.boltops.com)

[![BoltOps Learn Badge](https://img.boltops.com/boltops-learn/boltops-learn.png)](https://learn.boltops.com)

A DynamoDB ORM that is ActiveModel compatible.

## Dynomite Docs

* [Database Dynomite](https://v5.docs.rubyonjets.com/docs/database/dynamodb/)

## Run the tests

Start DynamoDB Local in a separate terminal.

    docker run --rm -p 127.0.0.1:8000:8000 amazon/dynamodb-local

From the repository root, run the suite.

    bundle install
    bundle exec rspec --order random

Each run creates a unique table namespace and removes its tables afterward.
The suite checks the Jets 7 engine API even before the framework ships.

To boot the example with a local Jets 7 checkout, run these commands from
the repository root.

    cd spec/jets7
    export JETS_PATH=/path/to/jets7
    bundle install
    bundle exec ruby boot.rb

GitHub Actions also checks RubyGems on pushes, pull requests and Mondays.
Once a Jets 7 release or prerelease is available, CI boots the example
against the latest 7.x version and checks its preview namespace.
