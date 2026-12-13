# MoonClaw streaming example

Build the [SDK and the matching native agent](../README.md) first.
Run `npm ci` in this directory, then `npm start` to stream notifications
from the configured model. This example sends the prompt `Hello?`.

For a fully offline check, run `npm test` in the parent directory. The
same [MoonBit example](main.mbt) then runs against a local fixture.
