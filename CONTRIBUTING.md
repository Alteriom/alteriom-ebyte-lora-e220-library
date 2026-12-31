# Contributing to alteriom-ebyte-lora-e220-library

Thank you for considering contributing to this project!

## How to Contribute

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/my-new-feature`
3. **Make your changes**
4. **Commit your changes**: `git commit -am 'Add some feature'`
5. **Push to the branch**: `git push origin feature/my-new-feature`
6. **Submit a pull request**

## Code Style

- Follow existing code style and conventions
- Write clear, descriptive commit messages
- Add tests for new features
- Update documentation as needed

## Reporting Bugs

Please use the GitHub issue tracker to report bugs. Include:
- Clear description of the bug
- Steps to reproduce
- Expected behavior
- Actual behavior
- Environment details (OS, Node version, etc.)

## Pull Request Process

1. Ensure all tests pass
2. Update the README.md with details of changes if needed
3. Add an entry under `## [Unreleased]` in CHANGELOG.md, following the [Keep a Changelog](https://keepachangelog.com/) format
4. The PR will be merged once you have the sign-off of at least one maintainer

## Releasing

A maintainer releases a version by pushing a tag; the steps, the credentials and what to do when a release run fails are in [docs/releasing.md](docs/releasing.md). The **Release check** job of every pull request runs `scripts/validate-library.sh`, which fails when the version files disagree, the changelog lacks the version, or a registry package would be incomplete.

## Code of Conduct

Please read [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for details on our code of conduct.

Thank you for contributing!
