# Table Data Extraction for Sales Opportunities to Google Sheets

An introductory UiPath Academy template used to explore Studio Web, Studio Desktop, web table extraction, and Google Workspace activities.

## Workflow

The automation:

1. Starts from a manual trigger.
2. Opens a sample sales-opportunities page.
3. Extracts the page's tabular data into a DataTable.
4. Creates a Google Sheets spreadsheet.
5. Writes the extracted rows to `Sheet1`.
6. Downloads the generated spreadsheet for use as an email attachment.
7. Prepares the result through a Gmail activity.

![UiPath workflow overview](./docs/images/workflow-overview.png)

## Learning outcome

The template was first opened in Studio Web and then configured and run in Studio Desktop. It was subsequently published and executed successfully in the cloud environment.

![Successful automation execution](./docs/images/successful-execution.png)

## Challenge encountered

The workflow initially failed to find `Sheet1` while Google Sheets was using Portuguese worksheet naming. Changing visible activity fields to `Página1` did not expose or resolve every expected reference. Switching the spreadsheet environment to English aligned the generated worksheet name with the template and allowed the run to complete.

The exact location of the remaining reference was not confirmed, so this is documented as a localization learning challenge rather than a UiPath defect.

## Requirements

- UiPath Studio with the project dependencies restored.
- Authorized Google Drive, Google Sheets, and Gmail connections.
- Review of all account-specific activity connections before execution.

## Source availability

This exercise is based on an official introductory template rather than an original automation. Its local UiPath source files are intentionally excluded from the public repository; this page and the reviewed screenshots document the learning outcome. Future original experiments can include sanitized XAML and project files when they add meaningful technical evidence.
