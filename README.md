<div align="center">

# 🎸 bocchi-the-server

### A hand-written HTTP/1.1 server in C++98, dressed up as the Kessoku Band fan site.

![Language](https://img.shields.io/badge/Language-C%2B%2B98-00599C?style=flat&logo=c%2B%2B&logoColor=white)
![School](https://img.shields.io/badge/School-42-000000?style=flat)
![Protocol](https://img.shields.io/badge/Protocol-HTTP%2F1.1-blue?style=flat)
![Platform](https://img.shields.io/badge/Platform-Linux-yellow?style=flat)
![Docker](https://img.shields.io/badge/Docker-ready-2496ED?style=flat&logo=docker&logoColor=white)
![Status](https://img.shields.io/badge/Status-Demo%20Ready-success?style=flat)

**This is not a website framework.** It is a from-scratch HTTP/1.1 server built around Linux `epoll`, non-blocking sockets, a custom config parser, request/response state machines, file uploads, and CGI execution.

The Bocchi the Rock frontend is the demo harness: every page exercises a different part of the engine.

</div>

<p align="center">
  <img src="docs/gifs/00-hero.gif" alt="Live demo: full Kessoku SERVER tour" width="800">
</p>
<p align="center"><sub>Live split demo — full tour of the Kessoku SERVER demo deck.</sub></p>

---

## 📖 Table of Contents

- [🚀 Quick Start](#quick-start)
- [🗺️ Demo Map](#demo-map)
- [🎸 The Tour](#the-tour)
  - [Main Posting — Static Serving](#main-posting)
  - [Song Requests — POST + Multipart + CGI](#song-requests)
  - [Equipment Room — PHP CGI + DELETE](#equipment-room)
  - [Café — Cookies + CGI Environment](#cafe)
  - [Backstage — CGI Error Gallery](#backstage)
  - [Test Bench — Routing Matrix](#test-bench)
- [⚡ Capability Gallery](#capability-gallery)
- [🏗️ How It Works](#architecture)
- [🐳 Run It](#run-it)
- [⚙️ Configuration](#configuration)
- [🧭 Project Layout](#project-layout)
- [👥 Team & Contributions](#team)
- [⚠️ Demo Limits & Security](#limits)
- [📜 License & Fan Project Disclaimer](#license)
- [🙏 Credits](#credits)

---

<a id="quick-start"></a>
## 🚀 Quick Start

```bash
docker compose up --build
```

Then open:

```text
http://localhost:8080
```

Stop it with:

```bash
docker compose down
```

The first build takes a few minutes because the image installs the compiler, PHP-CGI, and Python. After that, no host dependencies are required.

<p align="center">
  <img src="docs/gifs/01-quick-start.gif" alt="Live demo: terminal to browser startup" width="800">
</p>
<p align="center"><sub>Live split demo — Docker startup, health check, and first request.</sub></p>

---

<a id="demo-map"></a>
## 🗺️ Demo Map

| Route | Page | What it demonstrates |
| :--- | :--- | :--- |
| `/` | Main Posting | Static files, MIME types, images, keep-alive |
| `/sites/song_request.html` | Song Requests | `POST`, multipart/form-data, file upload, CGI stdin |
| `/cgi-bin/equipment.php` | Equipment Room | PHP CGI, filesystem listing, `DELETE` |
| `/cgi-bin/session.py` | Café | Cookies, `Set-Cookie`, CGI environment |
| `/cgi-bin/backstage.py` | Backstage | Python CGI, generated HTML, error-page gallery |
| `/sites/test_bench.html` | Test Bench | The full routing matrix in one place |
| `/folder/` | Folder | Directory autoindex |
| `/sites/resources/` | Resources | Autoindex over the image/asset folder |
| `/uploads/` | Uploads | Autoindex over uploaded files |
| `/old` | Redirect | `301` redirect to `/` |
| `/does-not-exist` | 404 | Custom themed error page |

---

<a id="the-tour"></a>
## 🎸 The Tour

Every page below is intentionally built around a server capability, not just a pretty layout.

<a id="main-posting"></a>
### 🎸 Main Posting — Static Serving

The landing page is the Kessoku Band “main posting”: a zine-style page with images, tape, halftone textures, and a fixed navigation deck.

<p align="center">
  <img src="docs/gifs/02-landing.gif" alt="Landing page demo: static files, MIME types, chunked responses, and server logs" width="800">
</p>
<p align="center"><sub>Live split demo — landing page on the left, real curl headers and server logs on the right.</sub></p>

**Server features on display**

- Static file resolution from `./www`
- `index.html` fallback
- MIME type detection for HTML, JPEG, PNG, etc.
- Nested asset paths under `/sites/resources/`
- Persistent connections / keep-alive

```bash
curl -I http://localhost:8080/
```

**Relevant config**

```nginx
root ./www;
index index.html;
```

---

<a id="song-requests"></a>
### 📝 Song Requests — POST + Multipart + CGI

The Song Requests page is a real form that sends `multipart/form-data` to a Python CGI script. It accepts a fan name, song title, message, and optional attachment.

<p align="center">
  <img src="docs/gifs/03-song-request-form.gif" alt="Live demo: filling the song request form" width="800">
</p>
<p align="center"><sub>Live split demo — filling the form, submitting it, and watching the CGI request land.</sub></p>

<p align="center">
  <img src="docs/gifs/04-song-request-upload.gif" alt="Live demo: uploaded file served back from the CGI upload directory" width="800">
</p>
<p align="center"><sub>Live split demo — the uploaded attachment served back by the C++ server.</sub></p>

**Server features on display**

- `POST` request handling
- Multipart form bodies routed to CGI, with regular multipart uploads handled by the C++ body parser
- File upload with path sanitization
- CGI stdin/stdout piping
- Generated HTML response from Python

```bash
curl -F fan_name=Youssef \
     -F song_title="Guitar, Loneliness and Blue Planet" \
     -F message="One more encore!" \
     -F attachment=@README.md \
     http://localhost:8080/cgi-bin/song_request.py
```

Uploaded files land in `www/cgi-bin/uploads/` and are served back through the server.

---

<a id="equipment-room"></a>
### 📦 Equipment Room — PHP CGI + DELETE

The Equipment Room lists the files currently sitting in the CGI upload directory. Each file is rendered as a cassette tape with a “shred” button.

<p align="center">
  <img src="docs/gifs/05-equipment-list.gif" alt="Live demo: equipment room file listing" width="800">
</p>
<p align="center"><sub>Live split demo — PHP CGI listing the upload directory.</sub></p>

<p align="center">
  <img src="docs/gifs/06-equipment-delete.gif" alt="Live demo: deleting a file with DELETE" width="800">
</p>
<p align="center"><sub>Live split demo — DELETE removes a file, then the page reloads without it.</sub></p>

**Server features on display**

- PHP CGI execution
- Filesystem traversal with `RecursiveDirectoryIterator`
- `DELETE` routing
- Static file removal after a successful delete
- Autoindex on `/uploads/`

```bash
curl -X DELETE http://localhost:8080/cgi-bin/uploads/example.txt
```

> The delete action is demo-only and has no authentication. Do not expose it publicly without restrictions.

---

<a id="cafe"></a>
### 🍪 Café — Cookies + CGI Environment

The Café page is a session-tracking demo. It stamps a cookie, validates it against a server-side “vault,” and lets you corrupt or wipe the state.

<p align="center">
  <img src="docs/gifs/07-session-cookie.gif" alt="Live demo: stamping a session cookie" width="800">
</p>
<p align="center"><sub>Live split demo — Set-Cookie, browser state, and the server-side session vault.</sub></p>

<p align="center">
  <img src="docs/gifs/08-session-validation.gif" alt="Live demo: corrupting and validating the session" width="800">
</p>
<p align="center"><sub>Live split demo — corrupting the cookie and watching vault validation fail.</sub></p>

**Server features on display**

- CGI response headers
- `Set-Cookie` passthrough
- `HTTP_COOKIE` environment variable
- Server-side file vault under `www/cgi-bin/session_vault/`
- State mutation through query parameters

```bash
curl -i 'http://localhost:8080/cgi-bin/session.py?action=stamp'
```

---

<a id="backstage"></a>
### 🎛 Backstage — CGI Error Gallery

Backstage scans `www/pages/` and builds a gallery of every themed error page: `400`, `403`, `404`, `405`, `408`, `413`, `500`, `501`, `504`, `505`, and friends.

<p align="center">
  <img src="docs/gifs/09-backstage-errors.gif" alt="Live demo: backstage error page gallery" width="800">
</p>
<p align="center"><sub>Live split demo — CGI-generated gallery of every custom error page.</sub></p>

**Server features on display**

- Python CGI
- Directory scanning
- Dynamic HTML generation
- Custom error pages served by the C++ response layer

```bash
curl -i http://localhost:8080/cgi-bin/backstage.py
```

---

<a id="test-bench"></a>
### 🧪 Test Bench — Routing Matrix

The Test Bench is the control room: it links every demo route by capability, so you can walk through the server without remembering URLs.

<p align="center">
  <img src="docs/gifs/10-test-bench.gif" alt="Live demo: test bench routing matrix" width="800">
</p>
<p align="center"><sub>Live split demo — the routing matrix that links every capability.</sub></p>

Open it at:

```text
http://localhost:8080/sites/test_bench.html
```

---

<a id="capability-gallery"></a>
## ⚡ Capability Gallery

Short terminal/HTTP demos, separated from the website tour.

### Autoindex

<p align="center">
  <img src="docs/gifs/11-autoindex.gif" alt="Live demo: directory autoindex" width="800">
</p>
<p align="center"><sub>Live split demo — autoindex over /folder/ and /sites/resources/.</sub></p>

```bash
curl http://localhost:8080/folder/
curl http://localhost:8080/sites/resources/
```

### Redirect

<p align="center">
  <img src="docs/gifs/12-redirect.gif" alt="Live demo: 301 redirect" width="800">
</p>
<p align="center"><sub>Live split demo — 301 response, Location header, and browser following it.</sub></p>

```bash
curl -i http://localhost:8080/old
```

### Custom Error Pages

<p align="center">
  <img src="docs/gifs/13-error-pages.gif" alt="Live demo: custom error pages" width="800">
</p>
<p align="center"><sub>Live split demo — request a missing route and get the themed 404 page.</sub></p>

```bash
curl -i http://localhost:8080/does-not-exist
```

### Keep-Alive, Pipelining, and Chunked Responses

<p align="center">
  <img src="docs/gifs/14-keepalive-chunked.gif" alt="Live demo: keep-alive and chunked response" width="800">
</p>
<p align="center"><sub>Live split demo — one reused connection, chunked responses, real curl trace.</sub></p>

```bash
curl -v http://localhost:8080/
```

### CGI Environment

<p align="center">
  <img src="docs/gifs/15-cgi-environment.gif" alt="Live demo: CGI environment variables" width="800">
</p>
<p align="center"><sub>Live split demo — CGI/1.1 environment variables echoed back by PHP.</sub></p>

```bash
curl 'http://localhost:8080/cgi-bin/test.php?name=bocchi'
```

### Virtual Hosts

Virtual-host matching is implemented in the server. The default showcase config exposes one server, so to demonstrate this feature add a second `server` block with a different `listen` port or `server_name`, then compare:

```bash
curl -H 'Host: localhost' http://localhost:8080/
```

<p align="center">
  <img src="docs/gifs/16-virtual-hosts.gif" alt="Live demo: virtual host routing" width="800">
</p>
<p align="center"><sub>Live split demo — Host header routing to a second server block.</sub></p>

---

<a id="architecture"></a>
## 🏗️ How It Works

```mermaid
flowchart LR
    A[Client] --> B[epoll event loop]
    B --> C[HTTP request parser]
    C --> D[Config resolver]
    D --> E{Route}
    E -->|Static| F[File + MIME]
    E -->|CGI| G[fork / execve + pipes]
    F --> H[Chunked response]
    G --> H
    H --> A
```

| Component | Responsibility |
| :--- | :--- |
| **Server / event loop** | `epoll_create1`, `epoll_ctl`, `epoll_wait`; accepts clients and switches between read/write readiness |
| **Configuration** | Tokenizer and parser for `server` / `location` blocks, directives, inheritance, and route resolution |
| **Request parser** | Three-phase state machine: request line → headers → body; handles `Content-Length`, chunked bodies, and multipart forms |
| **Response layer** | Routes methods, builds headers, serves files, handles redirects/errors, and streams chunked bodies |
| **CGI layer** | `fork` / `execve` child process with pipes for stdin/stdout and CGI/1.1 environment variables |

### Key design choices

- **Non-blocking I/O:** all sockets are non-blocking so one thread can manage many clients.
- **Readiness-based `epoll`:** client state moves between `EPOLLIN` and `EPOLLOUT`.
- **Chunked responses:** responses are streamed in chunks for keep-alive compatibility.
- **Client-owned state:** each connection owns its parser and response objects, freed on disconnect.
- **Config-driven behavior:** routes, uploads, CGI, autoindex, redirects, and limits come from the config file.

---

<a id="run-it"></a>
## 🐳 Run It

### Docker — recommended

```bash
docker compose up --build
```

The image contains everything needed to run the demo:

- C++98 compiler for the build stage
- `php-cgi` for PHP scripts
- `python3` for Python CGI
- The compiled `ft_webserver` binary
- The `conf/` and `www/` trees

The container listens on `0.0.0.0:8080`.

### Local build

Requirements:

- Linux
- `g++` / `c++` with C++98 support
- `php-cgi` for PHP CGI
- `python3` for Python CGI

```bash
make
./ft_webserver conf/configExample.conf
```

Run from the repository root. The CGI scripts use paths relative to the working directory.

### Makefile targets

| Target | Purpose |
| :--- | :--- |
| `make` | Build the server |
| `make run` | Build and run with `conf/configExample.conf` |
| `make debug` | Rebuild with AddressSanitizer |
| `make clean` | Remove object files |
| `make fclean` | Remove object files and the binary |
| `make re` | Rebuild from scratch |
| `make docker-build` | Build the Docker image |
| `make docker-up` | Build and start the Docker stack |
| `make docker-down` | Stop the Docker stack |

---

<a id="configuration"></a>
## ⚙️ Configuration

The showcase config is [`conf/configExample.conf`](conf/configExample.conf):

```nginx
server
{
    listen 0.0.0.0:8080;
    server_name localhost;
    client_max_body_size 10m;

    root ./www;
    index index.html;

    location / {
        upload_store ./www/uploads;
        allow GET POST DELETE;
    }

    location /uploads {
        upload_store ./www/uploads;
        allow GET POST DELETE;
        autoindex on;
    }

    location /cgi-bin {
        upload_store ./www/uploads;
        cgi .php /usr/bin/php-cgi;
        cgi .py /usr/bin/python3;
        autoindex on;
    }

    location /folder {
        autoindex on;
    }

    location /sites/resources {
        autoindex on;
    }

    location /old {
        return 301 /;
    }
}
```

| Directive | Purpose |
| :--- | :--- |
| `listen` | IP and port to bind |
| `server_name` | Virtual-host name |
| `root` | Document root |
| `index` | Default file for directory requests |
| `client_max_body_size` | Maximum request body size |
| `location` | Longest-prefix route block |
| `upload_store` | Directory used for body/upload storage |
| `cgi` | Extension → interpreter mapping |
| `autoindex` | Enable directory listings |
| `allow` | Allowed HTTP methods |
| `return` | Redirect response |

---

<a id="project-layout"></a>
## 🧭 Project Layout

```text
.
├── conf/
│   └── configExample.conf
├── docs/
│   └── gifs/
│       ├── 00-hero.gif
│       ├── 02-landing.gif
│       └── ... (one clip per capability)
├── includes/
│   ├── cgi/
│   ├── config/
│   ├── request/
│   ├── response/
│   ├── server/
│   └── utils/
├── src/
│   ├── cgi/
│   ├── config/
│   ├── request/
│   ├── response/
│   ├── server/
│   ├── utils/
│   └── ft_webserver.cpp
├── www/
│   ├── cgi-bin/
│   ├── folder/
│   ├── pages/
│   ├── sites/
│   ├── uploads/
│   └── index.html
├── Dockerfile
├── docker-compose.yml
├── .dockerignore
└── Makefile
```

---

<a id="team"></a>
## 👥 Team & Contributions

<div align="center">

### Kessoku SERVER Tech Crew

</div>

| Contributor | Contributions |
| :--- | :--- |
| **Youssef Hossni** ([Sfeso13](https://github.com/Sfeso13)) | Configuration parser and resolution, response utilities/static serving, CGI environment and execution, server refactors, the Bocchi-themed frontend and CGI demos, Docker/portability work, and this showcase README. |
| **Zakaria Jaddad** ([zakaria-jaddad](https://github.com/zakaria-jaddad)) | Original project lead. HTTP request parser, core server/event loop, response crafting, error pages, utilities, original test suite, and original project documentation. |
| **XTREME0** | Early server/network foundation: the first socket server, epoll/multi-interface groundwork, early request URI/chunked parsing, and initial GET/DELETE response work. Commit history uses the local `XTREME0` identity. |

### Fork & showcase note

This repository is a showcase fork of the original 42 `ft_webserver` project. The fork focuses on making the server easy to run and presenting the themed demo site cleanly.

The Python test suite from the original working tree is not included in this fork. The demo is validated manually through the website and the commands shown above.

---

<a id="limits"></a>
## ⚠️ Demo Limits & Security

This is an educational demo, not a hardened public service.

- CGI execution and upload endpoints have **no authentication**.
- The Equipment Room exposes a file-delete action.
- Uploads and session files are ephemeral inside Docker unless you add a volume.
- The server uses Linux-specific `epoll`.
- The default config is designed for demo use, not multi-tenant hosting.
- Do not expose this directly to the public internet without adding restrictions and sandboxing.

---

<a id="license"></a>
## 📜 License & Fan Project Disclaimer

This is a fan project made for educational and portfolio purposes.

**Bocchi the Rock!** and its characters, artwork, and related assets belong to their respective rights holders. The themed pages are not affiliated with or endorsed by the franchise.

No open-source license file is currently included. Contact the authors before redistributing the code or assets.

---

<a id="credits"></a>
## 🙏 Credits

- **42 School** — `ft_webserver` / `webserv` curriculum project
- **Zakaria Jaddad** — original project foundation
- **Bocchi the Rock!** — inspiration and demo theme
- **Kessoku Band** — spiritual QA department

---

<div align="center">

### 🎸 “That’s it. The server is literally just vibes and `epoll`.”

**Built with C++98, sockets, CGI, and an unreasonable amount of pink.**

</div>
