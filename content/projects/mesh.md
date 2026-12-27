---
title: MeshCompute
summary: A Rust platform for running scientific and general-purpose batch jobs across heterogeneous macOS and Linux workers.
category: Distributed computing
technologies: [Rust, SQLite, gRPC, macOS, Linux]
status: Active
github: https://github.com/eganeganegan/MeshCompute
docs: https://github.com/eganeganegan/MeshCompute#readme
order: 1
---

## Controller and workers

The controller tracks registered workers, queued jobs, and results in SQLite. Workers advertise their capabilities and run compatible native jobs. Job placement uses explicit platform and backend compatibility.
