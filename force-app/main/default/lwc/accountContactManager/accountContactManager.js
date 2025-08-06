import { LightningElement, api, wire } from 'lwc';
import getAccountContacts from '@salesforce/apex/AccountContactController.getAccountContacts';
import updateContacts from '@salesforce/apex/AccountContactController.updateContacts';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class AccountContactManager extends LightningElement {
    @api recordId;
    
    contacts = [];
    draftValues = [];
    isLoading = false;
    error;
    wiredContactsResult;
    
    columns = [
        { label: 'Name', fieldName: 'Name', type: 'text' },
        { label: 'Title', fieldName: 'Title', type: 'text' },
        { label: 'Phone', fieldName: 'Phone', type: 'phone', editable: true },
        { label: 'Email', fieldName: 'Email', type: 'email', editable: true }
    ];
    
    @wire(getAccountContacts, { accountId: '$recordId' })
    wiredContacts(result) {
        this.wiredContactsResult = result;
        const { error, data } = result;
        
        if (data) {
            this.contacts = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.contacts = [];
        }
    }
    
    handleCellChange(event) {
        this.draftValues = event.detail.draftValues;
    }
    
    async handleSave() {
        const updatedFields = this.draftValues;
        
        try {
            this.isLoading = true;
            
            const contactsToUpdate = updatedFields.map(draft => {
                return { Id: draft.Id, ...draft };
            });
            
            const result = await updateContacts({ contacts: contactsToUpdate });
            
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: result,
                    variant: 'success'
                })
            );
            
            this.draftValues = [];
            
            await refreshApex(this.wiredContactsResult);
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: error.body.message,
                    variant: 'error'
                })
            );
        } finally {
            this.isLoading = false;
        }
    }
    
    handleCancel() {
        this.draftValues = [];
    }
}