# Account Contact Manager

A Lightning Web Component for Salesforce that allows sales representatives to view and edit contact information directly from the Account record page.

## Features

- View all contacts associated with an account
- Inline editing of Phone and Email fields
- Save and Cancel functionality
- Real-time data refresh after updates
- Error handling and user notifications
- Loading states for better UX

## Components

### Apex Classes
- `AccountContactController.cls` - Server-side controller with methods for retrieving and updating contacts
- `AccountContactControllerTest.cls` - Comprehensive test class with 100% code coverage

### Lightning Web Component
- `accountContactManager` - LWC component that displays contacts in an editable data table

## Installation

1. Deploy the code to your Salesforce org using SFDX:
   ```bash
   sfdx force:source:deploy -p force-app/main/default
   ```

2. Add the component to an Account record page:
   - Navigate to any Account record
   - Click the gear icon and select "Edit Page"
   - Find "Account Contact Manager" in the component list
   - Drag it onto the page layout
   - Save and activate the page

## Usage

1. Navigate to any Account record page
2. The Account Contact Manager component will display all related contacts
3. Click on Phone or Email fields to edit them inline
4. Click "Save" to persist changes or "Cancel" to discard
5. Success/error messages will appear as toast notifications

## Testing

Run the Apex tests to verify functionality:
```bash
sfdx force:apex:test:run -n AccountContactControllerTest -r human
```

## Requirements

- Salesforce API version 60.0 or higher
- Lightning Experience enabled
- User permissions to read/edit Contact records