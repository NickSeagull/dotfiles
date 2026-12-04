---
name: verify-workstation-appearance
description: Check shared visual changes on the Mac and NixOS tower using live screenshots captured remotely from either workstation. Use before marking a shared appearance change verified on both hosts.
---

# Verify shared workstation appearance

1. Read the [capture and comparison procedure](references/remote-comparison.md). Use the same representative test scene on both workstations.
2. Compare the live local screenshot with a live screenshot captured on the other workstation. Confirm the active revision on each host. For a shared change, verify the first active host before promoting the change to the second, then capture and compare both active results before reporting completion.
3. Record what matches, what differs by accepted platform exception, and what remains unverified. Report activation and visual verification separately.

The bidirectional capture mechanism is not deployed by this skill. Until it is implemented and tested, report remote capture as unavailable instead of substituting an old image or a build.
