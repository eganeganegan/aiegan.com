---
title: ProteinTTY
summary: An experiment in viewing protein structures directly in a terminal.
status: Experimental
category: Terminal visualization
technologies: [C++, Terminal graphics]
year: 2026
github: https://github.com/eganeganegan/ProteinTTY
featured: true
order: 20
---

## A structure inside a terminal

ProteinTTY explores what a protein visualization can convey within the constraints of a terminal. A terminal view is an interesting rendering problem because a structure has to remain recognizable at a much lower display resolution.

## The design question

A backbone trace is a useful starting point. It preserves the order of the chain while leaving room for choices about how to communicate depth, orientation, and shape.
