# Catalogue scripts on Windows and macOS

Niamh Fitzgerald, 28 November 2026. This branch holds only a GitHub Actions workflow and its outputs. It is not a branch of the package.

The workflow (`.github/workflows/catalogue-os.yml`) checks out GSK-Biostatistics/multigrain at `31ada01` (`gsd-build-spending`) and the error catalogue from `stress-test-errors-31ada01` on this fork. It installs multigrain on Windows, macOS and Linux runners, with R release and current CRAN packages. Then it runs every script in `dev/review/stress_test/reprex/` from the package root, and the test suite.

The outputs are committed to `results/<OS>/`: one `.out` file per script, `_status.txt` (script, exit status, seconds), `_tests.txt` (test suite summary) and `_session.txt` (R and package versions). The Linux run is the control: the catalogue's own outputs were captured with R 4.3.3 and older package versions, so a difference that also shows on Linux comes from the versions, not the operating system.

The comparison with the catalogue is written up in `dev/review/stress_test/` on `stress-test-errors-31ada01`.
