# Personal workstations

Shared behavior and machine-specific differences across the personal workstations, including their keyboard workflows.

## Language

**Workstation feature**:
A user-facing capability, such as dictation or window management, with one owner across the workstations. It includes the shared behavior and the differences required by each platform.
_Avoid_: Tool list, when referring to the capability rather than its applications.

**Shared intent**:
The behavior the user expects from a workstation feature on both machines, independent of how each platform provides it.
_Avoid_: Identical behavior, when the platforms have accepted differences.

**Platform exception**:
An explicit difference from shared intent required or accepted for one operating system. It remains part of the owning workstation feature.

**Desktop mode**:
A temporary keyboard mode in which keys act on windows, workspaces, and monitors rather than entering text. Leaving it restores normal application input.
_Avoid_: Action layer, which requires holding a typing key.

**Desktop escape**:
A manual operation that leaves desktop control and restores usable access without closing applications or ending the graphical session.
_Avoid_: Emergency disable, which turns off input remapping rather than desktop management.

**Shared workspace**:
One of the workstation's ten numbered desktop contexts, with the same identity when moved between monitors. It is local to that workstation and does not synchronize open windows between machines.
_Avoid_: Space, when referring to this context rather than macOS native Spaces.

**Action layer**:
A set of keyboard actions available while an ordinary typing key is held. The held key selects the set; a key pressed with the opposite hand selects an action within it.
_Avoid_: Chord, when referring to the entire layer rather than a specific key combination.

**Home-row modifier**:
A home-row key that types its ordinary character when tapped and acts as a modifier while intentionally held. Matching fingers on the two hands provide the same modifier.

**Emergency disable**:
A keyboard-workflow state in which remapping is off and ordinary typing is restored. It persists until remapping is explicitly enabled again.
