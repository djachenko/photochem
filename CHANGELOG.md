# Changelog
All notable changes to this project will be documented in this file. See [conventional commits](https://www.conventionalcommits.org/) for commit guidelines.

- - -
## 0.1.0 - 2026-12-08
#### Features
- pre-alert window as a two-tier setting - (f1f657f) - Igor Djachenko
- geiger pre-alert - (3d3b2d8) - Igor Djachenko
- 2TANK and 3TANK RENEW C-41 processes - (6c2c42e) - Igor Djachenko
- preparing screen shows the full ring and a big start button - (3f5215f) - Igor Djachenko
- haptics on pre-alert and stage end - (732d583) - Igor Djachenko
- countdown driver and drum timer - (a775027) - Igor Djachenko
- Xcode previews through the real container - (8850f63) - Igor Djachenko
- smooth ring and rolling digits in CircleTimerView - (0d7b055) - Igor Djachenko
- entry points to process spec - (4557e02) - Igor Djachenko
- process spec screen - (1a0abf0) - Igor Djachenko
- time sensitive notifications - (fffcc45) - Igor Djachenko
- live activity from runner - (dce94c4) - Igor Djachenko
- live activity service - (b0d4a49) - Igor Djachenko
- settings entry point in kit list - (6016da0) - Igor Djachenko
- settings screen - (1e98f76) - Igor Djachenko
- remote config fetch with etag - (a429a15) - Igor Djachenko
- start session from kit detail - (7c6bec6) - Igor Djachenko
- runner and summary screens - (534448d) - Igor Djachenko
- circle timer view - (3c3e72f) - Igor Djachenko
- new session sheet - (9f2e1d0) - Igor Djachenko
- session runner state machine - (c501615) - Igor Djachenko
- notification service - (139fbab) - Igor Djachenko
- sound service - (2810d20) - Igor Djachenko
- alert sounds - (34d1dde) - Igor Djachenko
- session recovery dialog - (bb718cf) - Igor Djachenko
- session history screen - (9df1ca5) - Igor Djachenko
- kit detail screen - (346ae12) - Igor Djachenko
- new kit sheet - (1e88648) - Igor Djachenko
- kit list screen - (1795da1) - Igor Djachenko
- DI registrations and model container - (e95bbe3) - Igor Djachenko
- config service - (35aec00) - Igor Djachenko
- settings store - (5fbf42c) - Igor Djachenko
- SwiftData models - (da98c02) - Igor Djachenko
- stage time calculator - (faf396a) - Igor Djachenko
- config parser with validation - (7c9e0d4) - Igor Djachenko
- time formatting - (5ebe608) - Igor Djachenko
- PhotochemCore package - (9b8e339) - Igor Djachenko
#### Bug Fixes
- correct 2TANK C-41 blix times - (0fdbeed) - Igor Djachenko
- seed previews without re-entering the resolver initializer - (ffb6001) - Igor Djachenko
- add mandatory trailing commas - (cc62394) - Igor Djachenko
- widget numbers are not localizable strings - (506b1d3) - Igor Djachenko
- no extra second on stage start - (00f10e9) - Igor Djachenko
- no UI strings left outside the catalog - (b3cff7e) - Igor Djachenko
- session status reads as status, not a button - (13b43c8) - Igor Djachenko
- empty kit detail screen - (6b07f96) - Igor Djachenko
#### Documentation
- use respectful language in project guide - (7d12241) - Igor Djachenko
- clarify README features and architecture - (30ff8fa) - Igor Djachenko
- refine application description - (70e7c4d) - Igor Djachenko
- describe timer workflow and development setup - (bb4882f) - Igor Djachenko
#### Tests
- cover bundled config integrity and persisted remote URLs - (28a3dc6) - Igor Djachenko
- account for bundled configuration dates in refresh result - (08b2aef) - Igor Djachenko
- every string catalog key is an identifier - (1e65db8) - Igor Djachenko
- runner state machine - (29922bc) - Igor Djachenko
#### Build system
- lint PhotochemCore with the SwiftLint plugin - (1d9d8f1) - Igor Djachenko
- shared scheme with test plan in a workspace - (e27ff48) - Igor Djachenko
- marketing version 0.0.0 before first release - (5a068c7) - Igor Djachenko
- justkit-swift from GitHub instead of local path - (024b5b7) - Igor Djachenko
- lint with SwiftLint build tool plugin - (bcb6371) - Igor Djachenko
- string catalog with generated symbols - (6623d4d) - Igor Djachenko
- widget extension target - (023b903) - Igor Djachenko
- unit test target - (5993465) - Igor Djachenko
#### Refactoring
- extract reusable Photochem module and app shell - (92711d6) - Igor Djachenko
- store FilmRange films as ClosedRange - (f5479c6) - Igor Djachenko
- config v2 — file per process - (97f2a59) - Igor Djachenko
- system singletons registered in SystemAssembly - (68dc046) - Igor Djachenko
- assembly per screen - (382c7f1) - Igor Djachenko
- DI container from JustKitDI - (1157134) - Igor Djachenko
- move UI strings to catalog - (e5c16cf) - Igor Djachenko
#### Miscellaneous Chores
- (**version**) 0.1.1 [skip ci] - (a3f035d) - repokit
- (**version**) 0.1.0 [skip ci] - (f7a9ed2) - repokit
- migrate to JustKitten 0.2.0 - (7dac029) - Igor Djachenko
- migrate project guidance to Codex - (37a2a3c) - Igor Djachenko
- replace SwiftLint build plugins with CLI linting - (5f92e37) - Igor Djachenko
- [repokit] update ci workflows - (f8ae4f9) - repokit
- [repokit] sync swift tooling - (6731075) - repokit
- inherit swiftlint rules from repokit base - (4dfc922) - Igor Djachenko
- [repokit] sync swift tooling - (14a1e9d) - repokit
- [repokit] update ci workflows - (6cedac0) - repokit
- [repokit] add .repokit to .gitignore - (c9d2ef6) - repokit
- project skeleton - (f11faf7) - Igor Djachenko
- repo skeleton - (95f07c5) - Igor Djachenko
#### Style
- fix lint warnings - (647da9f) - Igor Djachenko
- indented switch cases in PhotochemCore - (6577361) - Igor Djachenko
- indented switch cases - (2ef68bd) - Igor Djachenko
- trailing commas in NotificationService - (ef1a18a) - Igor Djachenko
- blank lines and switch indentation - (ba86849) - Igor Djachenko

- - -

## 0.1.1 - 2026-11-27
#### Bug Fixes
- correct 2TANK C-41 blix times - (0fdbeed) - Igor Djachenko
#### Tests
- account for bundled configuration dates in refresh result - (08b2aef) - Igor Djachenko
#### Miscellaneous Chores
- replace SwiftLint build plugins with CLI linting - (5f92e37) - Igor Djachenko

- - -

## 0.1.0 - 2026-10-20
#### Features
- pre-alert window as a two-tier setting - (f1f657f) - Igor Djachenko
- geiger pre-alert - (3d3b2d8) - Igor Djachenko
- 2TANK and 3TANK RENEW C-41 processes - (6c2c42e) - Igor Djachenko
- preparing screen shows the full ring and a big start button - (3f5215f) - Igor Djachenko
- haptics on pre-alert and stage end - (732d583) - Igor Djachenko
- countdown driver and drum timer - (a775027) - Igor Djachenko
- Xcode previews through the real container - (8850f63) - Igor Djachenko
- smooth ring and rolling digits in CircleTimerView - (0d7b055) - Igor Djachenko
- entry points to process spec - (4557e02) - Igor Djachenko
- process spec screen - (1a0abf0) - Igor Djachenko
- time sensitive notifications - (fffcc45) - Igor Djachenko
- live activity from runner - (dce94c4) - Igor Djachenko
- live activity service - (b0d4a49) - Igor Djachenko
- settings entry point in kit list - (6016da0) - Igor Djachenko
- settings screen - (1e98f76) - Igor Djachenko
- remote config fetch with etag - (a429a15) - Igor Djachenko
- start session from kit detail - (7c6bec6) - Igor Djachenko
- runner and summary screens - (534448d) - Igor Djachenko
- circle timer view - (3c3e72f) - Igor Djachenko
- new session sheet - (9f2e1d0) - Igor Djachenko
- session runner state machine - (c501615) - Igor Djachenko
- notification service - (139fbab) - Igor Djachenko
- sound service - (2810d20) - Igor Djachenko
- alert sounds - (34d1dde) - Igor Djachenko
- session recovery dialog - (bb718cf) - Igor Djachenko
- session history screen - (9df1ca5) - Igor Djachenko
- kit detail screen - (346ae12) - Igor Djachenko
- new kit sheet - (1e88648) - Igor Djachenko
- kit list screen - (1795da1) - Igor Djachenko
- DI registrations and model container - (e95bbe3) - Igor Djachenko
- config service - (35aec00) - Igor Djachenko
- settings store - (5fbf42c) - Igor Djachenko
- SwiftData models - (da98c02) - Igor Djachenko
- stage time calculator - (faf396a) - Igor Djachenko
- config parser with validation - (7c9e0d4) - Igor Djachenko
- time formatting - (5ebe608) - Igor Djachenko
- PhotochemCore package - (9b8e339) - Igor Djachenko
#### Bug Fixes
- seed previews without re-entering the resolver initializer - (ffb6001) - Igor Djachenko
- add mandatory trailing commas - (cc62394) - Igor Djachenko
- widget numbers are not localizable strings - (506b1d3) - Igor Djachenko
- no extra second on stage start - (00f10e9) - Igor Djachenko
- no UI strings left outside the catalog - (b3cff7e) - Igor Djachenko
- session status reads as status, not a button - (13b43c8) - Igor Djachenko
- empty kit detail screen - (6b07f96) - Igor Djachenko
#### Tests
- every string catalog key is an identifier - (1e65db8) - Igor Djachenko
- runner state machine - (29922bc) - Igor Djachenko
#### Build system
- lint PhotochemCore with the SwiftLint plugin - (1d9d8f1) - Igor Djachenko
- shared scheme with test plan in a workspace - (e27ff48) - Igor Djachenko
- marketing version 0.0.0 before first release - (5a068c7) - Igor Djachenko
- justkit-swift from GitHub instead of local path - (024b5b7) - Igor Djachenko
- lint with SwiftLint build tool plugin - (bcb6371) - Igor Djachenko
- string catalog with generated symbols - (6623d4d) - Igor Djachenko
- widget extension target - (023b903) - Igor Djachenko
- unit test target - (5993465) - Igor Djachenko
#### Refactoring
- store FilmRange films as ClosedRange - (f5479c6) - Igor Djachenko
- config v2 — file per process - (97f2a59) - Igor Djachenko
- system singletons registered in SystemAssembly - (68dc046) - Igor Djachenko
- assembly per screen - (382c7f1) - Igor Djachenko
- DI container from JustKitDI - (1157134) - Igor Djachenko
- move UI strings to catalog - (e5c16cf) - Igor Djachenko
#### Miscellaneous Chores
- [repokit] update ci workflows - (f8ae4f9) - repokit
- [repokit] sync swift tooling - (6731075) - repokit
- inherit swiftlint rules from repokit base - (4dfc922) - Igor Djachenko
- [repokit] sync swift tooling - (14a1e9d) - repokit
- [repokit] update ci workflows - (6cedac0) - repokit
- [repokit] add .repokit to .gitignore - (c9d2ef6) - repokit
- project skeleton - (f11faf7) - Igor Djachenko
- repo skeleton - (95f07c5) - Igor Djachenko
#### Style
- fix lint warnings - (647da9f) - Igor Djachenko
- indented switch cases in PhotochemCore - (6577361) - Igor Djachenko
- indented switch cases - (2ef68bd) - Igor Djachenko
- trailing commas in NotificationService - (ef1a18a) - Igor Djachenko
- blank lines and switch indentation - (ba86849) - Igor Djachenko

- - -

Changelog generated by [cocogitto](https://github.com/cocogitto/cocogitto).