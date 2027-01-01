---
title: Close to the platform.
category: Engineering
reading: 2 min read
art: orbit
description: An Osprey core and native Apple controls, with a deliberate boundary between them.
order: 2
date: 2026-10-22
---
## One place for decisions

Vigil’s application logic, state, and interface composition live in Osprey. A reusable native backend renders the interface and performs bounded platform operations. That boundary keeps security interpretation in the application rather than scattering it across platform adapters.

## Small changes, small updates

The design uses a centralized store and Osprey signals. Views depend on typed state slices, and keyed regions refresh when those dependencies change. The intention is to preserve the surrounding workspace while updating the part a person is using.

## Native is a responsibility

Native controls are a starting point. Keyboard use, VoiceOver, text sizing, memory lifetime, and behavior on physical devices still require verification. Building a native application does not make those obligations disappear.

Vigil remains in development. [Read about the project](/about/) for the current scope.
