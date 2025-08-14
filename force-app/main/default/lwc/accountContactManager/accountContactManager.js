import { LightningElement, api, wire } from 'lwc';
import getAccountContacts from '@salesforce/apex/AccountContactController.getAccountContacts';
import updateContacts from '@salesforce/apex/AccountContactController.updateContacts';
import searchAccountContacts from '@salesforce/apex/AccountContactController.searchAccountContacts';
import deleteContact from '@salesforce/apex/AccountContactController.deleteContact';
import updateSingleContact from '@salesforce/apex/AccountContactController.updateSingleContact';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class AccountContactManager extends LightningElement {
    @api recordId;
    
    contacts = [];
    filteredContacts = [];
    draftValues = [];
    isLoading = false;
    error;
    wiredContactsResult;
    
    // Search properties
    searchTerm = '';
    isSearching = false;
    searchTimeout;
    
    // Sorting properties
    sortedBy;
    sortedDirection = 'asc';
    
    // Modal properties
    showEditModal = false;
    showDeleteModal = false;
    editContact = {};
    contactToDelete = {};
    validationErrors = [];
    
    columns = [
        { label: 'Name', fieldName: 'Name', type: 'text', sortable: true },
        { label: 'Title', fieldName: 'Title', type: 'text', sortable: true },
        { label: 'Phone', fieldName: 'Phone', type: 'phone', editable: true, sortable: true },
        { label: 'Email', fieldName: 'Email', type: 'email', editable: true, sortable: true },
        {
            type: 'action',
            typeAttributes: {
                rowActions: [
                    { label: 'Edit', name: 'edit' },
                    { label: 'Delete', name: 'delete' }
                ]
            }
        }
    ];
    
    @wire(getAccountContacts, { accountId: '$recordId' })
    wiredContacts(result) {
        this.wiredContactsResult = result;
        const { error, data } = result;
        
        if (data) {
            this.contacts = data;
            this.filteredContacts = [...data];
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.contacts = [];
            this.filteredContacts = [];
        }
    }
    
    get noContactsFound() {
        return this.filteredContacts.length === 0 && !this.isSearching && !this.error;
    }
    
    handleSearch(event) {
        const searchValue = event.target.value;
        this.searchTerm = searchValue;
        
        clearTimeout(this.searchTimeout);
        
        this.searchTimeout = setTimeout(() => {
            this.performSearch();
        }, 300);
    }
    
    async performSearch() {
        try {
            this.isSearching = true;
            
            const result = await searchAccountContacts({
                accountId: this.recordId,
                searchTerm: this.searchTerm
            });
            
            this.filteredContacts = result;
            
            if (this.sortedBy) {
                this.sortData(this.sortedBy, this.sortedDirection);
            }
        } catch (error) {
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Search Error',
                    message: error.body.message,
                    variant: 'error'
                })
            );
        } finally {
            this.isSearching = false;
        }
    }
    
    handleSort(event) {
        const { fieldName: sortedBy, sortDirection } = event.detail;
        this.sortedBy = sortedBy;
        this.sortedDirection = sortDirection;
        this.sortData(sortedBy, sortDirection);
    }
    
    sortData(fieldName, direction) {
        const parseField = (contact, fieldName) => {
            return contact[fieldName] || '';
        };
        
        const isReverse = direction === 'asc' ? 1 : -1;
        
        this.filteredContacts = [...this.filteredContacts].sort((a, b) => {
            const aValue = parseField(a, fieldName);
            const bValue = parseField(b, fieldName);
            
            if (aValue < bValue) {
                return -1 * isReverse;
            } else if (aValue > bValue) {
                return 1 * isReverse;
            }
            return 0;
        });
    }
    
    handleRowAction(event) {
        const action = event.detail.action;
        const row = event.detail.row;
        
        switch (action.name) {
            case 'edit':
                this.openEditModal(row);
                break;
            case 'delete':
                this.openDeleteModal(row);
                break;
            default:
                break;
        }
    }
    
    openEditModal(contact) {
        this.editContact = { ...contact };
        this.validationErrors = [];
        this.showEditModal = true;
    }
    
    closeModal() {
        this.showEditModal = false;
        this.editContact = {};
        this.validationErrors = [];
    }
    
    handleFieldChange(event) {
        const field = event.target.dataset.field;
        this.editContact[field] = event.target.value;
    }
    
    validateContact(contact) {
        const errors = [];
        
        if (!contact.LastName || contact.LastName.trim() === '') {
            errors.push('Last Name is required');
        }
        
        if (contact.Email && contact.Email.trim() !== '') {
            const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
            if (!emailRegex.test(contact.Email)) {
                errors.push('Invalid email format');
            }
        }
        
        if (contact.Phone && contact.Phone.trim() !== '') {
            const phoneRegex = /^[\d\s\-\+\(\)]+$/;
            if (!phoneRegex.test(contact.Phone)) {
                errors.push('Invalid phone format');
            }
        }
        
        return {
            isValid: errors.length === 0,
            errors: errors
        };
    }
    
    async saveContact() {
        const validation = this.validateContact(this.editContact);
        
        if (!validation.isValid) {
            this.validationErrors = validation.errors;
            return;
        }
        
        try {
            this.isLoading = true;
            
            const result = await updateSingleContact({ contact: this.editContact });
            
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: result,
                    variant: 'success'
                })
            );
            
            this.closeModal();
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
    
    openDeleteModal(contact) {
        this.contactToDelete = contact;
        this.showDeleteModal = true;
    }
    
    closeDeleteModal() {
        this.showDeleteModal = false;
        this.contactToDelete = {};
    }
    
    async confirmDelete() {
        try {
            this.isLoading = true;
            
            const result = await deleteContact({ contactId: this.contactToDelete.Id });
            
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Success',
                    message: result,
                    variant: 'success'
                })
            );
            
            this.closeDeleteModal();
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