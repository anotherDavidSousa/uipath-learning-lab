# Outlook Email Data to Google Sheets

An original learning project built to explore UiPath without following a step-by-step template. The workflow reads selected Outlook messages, extracts structured transaction fields with regular expressions, stores the results in a DataTable, and appends them to Google Sheets.

## Workflow

1. Build an in-memory DataTable for the extracted fields.
2. Iterate through messages from a configured Outlook folder.
3. Read each message body and use regular expressions to extract the date, recipient, and value.
4. Add valid results to the DataTable and log messages that do not match the expected pattern.
5. Append the collected rows to a configured Google Sheets range.

![UiPath workflow overview](./docs/images/workflow-overview.png)

The test run produced structured spreadsheet rows from the selected messages.

![Sanitized Google Sheets result](./docs/images/sanitized-sheets-result.png)

## Concepts practiced

- Using a Sequence as the main workflow container.
- Creating and assigning variables.
- Building and populating an in-memory DataTable.
- Iterating over Outlook messages with `For Each Email`.
- Extracting predictable text fields with regular expressions.
- Applying conditional control flow before adding rows.
- Appending structured data through the Google Sheets integration.

## Setup

The public XAML has been sanitized and does not contain the original connection, folder, spreadsheet, or range identifiers. Before running it:

1. Restore the dependencies declared in `project.json`.
2. Configure an authorized Microsoft Outlook 365 connection.
3. Select the source mail folder and review the subject filter.
4. Configure an authorized Google Sheets connection.
5. Select the destination spreadsheet and range.
6. Review the regular expressions against non-sensitive sample messages before execution.

Use test accounts and synthetic data when adapting this project. The screenshots were reviewed before publication, but they remain learning evidence rather than reusable input data.
