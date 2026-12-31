# 03_follow — what is still missing, and who does it

One job: for each registry or record that does not show the version yet, the step that fixes it, prepared for a person.

## Inputs
- Working (this run): `.github/icm/02-release/stages/02_publish/output/publish.md`
- Reference (every run): `.github/icm/_shared/release.md`
- Reference (only when the release changed what a page of the site installs or shows): `.github/icm/_shared/documents.md`

Do NOT load: the other pipelines, other runs' output.

## Process
1. A registry the workflow missed: the step a person takes ([docs/releasing.md](../../../../../docs/releasing.md) "When a release run fails": "Re-run failed jobs", or a run of `release.yml` or `platformio-publish.yml` by hand from the tag), or the next patch number if the fault is in the code or a workflow of that tag. Never the same version twice on a registry that already has it.
2. Arduino Library Manager: the library is listed, so check that the indexer took the tag; if it did not, the pull request to `arduino/library-registry` a person opens to correct the repository's address (`docs/ARDUINO_LIBRARY_SUBMISSION.md`).
3. The site and `README.md`: if they name a version or an install line that changed, prepare the docs pull request here ([documents.md](../../../_shared/documents.md)).
4. Close the run: the draft releases or stale tags it left, said to the person, not deleted by the agent.

## Outputs
- follow.md → output/ — per registry or record: what is missing, the step that fixes it, and who does it.

## Human check
A person reads `follow.md` and does, or asks for, each step; the release is done when every registry in `publish.md` shows the version.
