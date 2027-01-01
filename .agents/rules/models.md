---
trigger: glob
description: "typeDiagram models and code generation"
globs: "docs/models.*, scripts/model*.py"
paths:
  - "docs/models.*"
  - "scripts/model*.py"
---

# Models 🗺️

- 📐 All models declared in [typeDiagram](https://typediagram.dev/docs/language-reference.html) (`docs/models.td`) + generated (`make _models`). ❌ hand-written models
- 🚧 Custom non-default model codegen framework = TODO; wire transfer target = [tdbin](https://typediagram.dev/docs/tdbin.html) once Osprey supported
- 🖼️ Diagrams = Mermaid or typeDiagram; ❌ ASCII art
