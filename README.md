# Idea Bulut's Toolbelt for Copado

Welcome to Idea Bulut's Toolbelt for Copado. This repository contains a collection of tools and utilities that I use to make  life easier for Copado Release Managers and Developers.

## Install

| Version | Install link |
|---|---|
| 1.0.0 (latest) | [Install](https://login.salesforce.com/packaging/installPackage.apexp?p0=04t8d000000EmVmAAK) |
| 0.2.0 | [Install](https://login.salesforce.com/packaging/installPackage.apexp?p0=04t8d000000EfmfAAC) |
| 0.1.0 | [Install](https://login.salesforce.com/packaging/installPackage.apexp?p0=04t8d000000EfhZAAS) |

## Features
 
### Scheduled Deployment File Remover
 - Frees up file storage on the Copado org by removing deployment files every week
 - Activate Scheduled Deployment File Remover flow
 - Each weekly run removes the files whose title starts with "Deploy" from successful deployments changed in the last 14 days. Files from older deployments are not touched: remove them once by hand, for example with Data Loader or the Files tab
 - To get an email when a run fails, set File Remover Fault Email in Setup > Custom Metadata Types > Toolbelt Setting > Default

### Auto select Attach file to deployment
 - Feature inspired by the idea posted on the Copado community: [Allow a way to attach deployment files by default when a User Story is promoted through 'Promote and Deploy'](https://success.copado.com/s/idea-list#0875p000000D7tSAAS)
 - Activate Auto select Attach file to deployment flow

### Prevention of deployment of a user story past its base branch
 - Feature inspired by the idea posted on the Copado community: [Improved Base Branch Enforcement for User Story Deployments](https://success.copado.com/s/idea-list#0875p000000D7tNAAS)
 - Activate User Story Current Branch Calculation flow
 - The flow fills in Current Branch when a user story is created and whenever its environment changes. User stories that already exist when you activate the flow get it the next time their environment changes. When the environment has no outgoing pipeline connection, for example the last environment of the pipeline, Current Branch is left blank
 - Assign Toolbelt for Copado - User Story Base Branch Control permission set to your users
 - The permission set gives read-only access to Current Branch: the flow sets it, and users can't change it
 - Remove edit access on Current Branch (User Story) from profiles and other permission sets. Package installs can give profiles that access, and users who can edit the field can change it to get past the check
 - Applies only to user stories that have a base branch. A story without a base branch, or whose current branch has not been calculated yet, can be promoted
 - To let release managers deploy past the base branch on purpose, assign them the Toolbelt for Copado - Base Branch Bypass permission set

### User story title addition
 - Adds the value of a user story field, by default the Jira key, to the start or the end of the user story title, for example `[PROJ-1234] Add new object` or `Add new object [PROJ-1234]`
 - When the key changes the tag is replaced, and when the key is cleared the tag is removed. After a change to the mode or the format, a story's tag is rewritten the next time the story is saved
 - Configure it in Setup > Custom Metadata Types > Toolbelt Setting > Default:
   - User Story Title Addition Enabled: turns the feature on (off by default)
   - User Story Title Addition Field: API name of the user story field to add, `copadoccmint__JIRA_key__c` by default
   - User Story Title Addition Mode: `Prefix` or `Suffix`
   - User Story Title Addition Format: `Brackets` for `[PROJ-1234]` (the default), `Colon` for `PROJ-1234:` or `Dash` for `PROJ-1234 -`. In Suffix mode the separator comes first: `Add new object: PROJ-1234`, `Add new object - PROJ-1234`
   - User Story Title Allow Truncation: when the title would exceed 255 characters, cut the end of the original title. When unchecked, the text is not cut and the addition is left out (a tag for an old key is removed so the title never shows the wrong key)

### Parent bundle story
 - Adds a Parent Bundle Story lookup to the user story: the bundle user story this story belongs to. Bundle stories can list their children in a Child Bundle Stories related list
 - Filled by hand for now; automatic filling from Copado bundles is planned
 - Assign the Toolbelt for Copado - User Story Base Branch Control permission set (it now also grants read and edit on Parent Bundle Story), and add the field and the related list to your user story page layouts

## Change log
- Unreleased
  - User story title addition
  - Added the Parent Bundle Story lookup on user stories
  - Fixed user stories without a base branch being blocked from promotion
  - Packaged flows updated to API version 62.0
  - Fixed the Scheduled Deployment File Remover failing on orgs with many deployments, and added a failure email
  - Fixed the README install link, which pointed to version 0.2.0 instead of the latest
  - Fixed the base branch control permission set letting users edit Current Branch, which let them get past the check
  - Added the Base Branch Bypass permission set, so release managers can deploy past the base branch on purpose
  - Added a format setting for the user story title addition: brackets, colon or dash
  - Current Branch is now also calculated when a user story is created, and for user stories without a base branch
- 1.0.0
  - Fixed empty user story base branch causing flow to fail problem
- 0.2.0
  - Prevention of deployment of a user story past its base branch
- 0.1.0
  - Initial release
