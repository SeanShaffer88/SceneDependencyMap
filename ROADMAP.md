# Scene Dependency Map Roadmap

The [Godot add-on](README.md) draws a map of scene and resource links. It flags missing files, dependency loops, and files that may be unused. A path that the game builds at run time can still be missed.

## Next

- Use the dock in a real Godot project on Windows. Verify search, filters, and opening a result. Add screenshots of the dock and the offline HTML report.
- Run the [existing checks](README.md#tests) on Godot 4.2 before listing it as supported.
- Add a small project that uses resource IDs. Check whether the map can follow a valid ID or clearly report that it cannot resolve the link.

Treat an unused-file flag as a lead, not permission to delete a file.
