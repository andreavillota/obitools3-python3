# Changelog

All notable changes introduced in this fork are documented in this file.

---

## v0.1 – July 2026

### Added

- Python 3.11 compatibility improvements.
- Updated installation instructions.
- Documentation for the Python 3 compatible fork.

### Fixed

- Fixed segmentation fault affecting `obi ls`.
- Corrected memory allocation in `obi_dms_formatted_infos()`.
- Fixed taxonomy import workflow.
- Updated deprecated Python C API calls required for Python 3.11.

### Tested

- Ubuntu 22.04
- Python 3.11
- NCBI taxonomy import (`obi import --taxdump`)
- DMS inspection (`obi ls`)
