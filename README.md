# Salesforce DX Project: Next Steps

Now that you’ve created a Salesforce DX project, what’s next? Here are some documentation resources to get you started.

## How Do You Plan to Deploy Your Changes?

Do you want to deploy a set of changes, or create a self-contained application? Choose a [development model](https://developer.salesforce.com/tools/vscode/en/user-guide/development-models).

## Configure Your Salesforce DX Project

The `sfdx-project.json` file contains useful configuration information for your project. See [Salesforce DX Project Configuration](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_ws_config.htm) in the _Salesforce DX Developer Guide_ for details about this file.

## Read All About It

- [Salesforce Extensions Documentation](https://developer.salesforce.com/tools/vscode/)
- [Salesforce CLI Setup Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_intro.htm)
- [Salesforce DX Developer Guide](https://developer.salesforce.com/docs/atlas.en-us.sfdx_dev.meta/sfdx_dev/sfdx_dev_intro.htm)
- [Salesforce CLI Command Reference](https://developer.salesforce.com/docs/atlas.en-us.sfdx_cli_reference.meta/sfdx_cli_reference/cli_reference.htm)

# Salesforce MCP Server

A Model Context Protocol (MCP) server for interacting with Salesforce APIs.

## Setup

1. Install dependencies:
   ```bash
   npm install
   ```

2. Copy `.env.example` to `.env` and fill in your Salesforce credentials:
   ```bash
   cp .env.example .env
   ```

3. Build the server:
   ```bash
   npm run build
   ```

## Usage

Start the server:
```bash
npm start
```

## Available Tools

### query_salesforce
Execute SOQL queries against Salesforce.

**Parameters:**
- `query` (string): SOQL query to execute

### create_record
Create a new record in Salesforce.

**Parameters:**
- `objectType` (string): Salesforce object type (e.g., Account, Contact)
- `data` (object): Record data to create

### update_record
Update an existing record in Salesforce.

**Parameters:**
- `objectType` (string): Salesforce object type
- `id` (string): Record ID to update
- `data` (object): Fields to update

### delete_record
Delete a record from Salesforce.

**Parameters:**
- `objectType` (string): Salesforce object type
- `id` (string): Record ID to delete
