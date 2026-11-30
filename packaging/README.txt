SpecForge for Linux
===================

Design APIs, attach processing rules, and generate OpenAPI/AsyncAPI specs, runnable Spring Boot / Camel code
and architecture diagrams. Everything runs on this computer; nothing is sent anywhere.

Start it
--------
tar -xzf SpecForge-*-linux-x64.tar.gz, then run SpecForge/bin/SpecForge from a terminal.
With the jar instead (Java 21 or later installed): ./start-specforge.sh

The terminal shows SpecForge's log, and your browser opens at http://localhost:8080. Keep it running while
you use SpecForge; press Ctrl+C to stop it.

Your projects
-------------
Saved in ~/.specforge. Back that folder up to keep your projects; delete it to start again.

Options
-------
Add them after the program name (or in a shortcut):
  --server.port=8090             use another port, if 8080 is taken
  --specforge.data-dir=~/specs    keep the projects somewhere else
  --specforge.open-browser=false don't open the browser

SpecForge only listens on this computer (127.0.0.1), so other computers can't reach it.

User guide: in the app (User guide in the top bar), or https://github.com/sameerumralkar/SpecForge-Linux
