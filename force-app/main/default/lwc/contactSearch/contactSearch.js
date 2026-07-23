import { LightningElement, track } from 'lwc';
import searchContacts from '@salesforce/apex/ContactSearchController.searchContacts';

const COLUMNS = [
    {
        label: 'Reference Number',
        fieldName: 'Reference_Number__c',
        type: 'text'
    },
    {
        label: 'Advisor Name',
        fieldName: 'Name',
        type: 'text'
    },
    {
        label: 'Email',
        fieldName: 'Email',
        type: 'email'
    },
    {
        label: 'Phone',
        fieldName: 'Phone',
        type: 'phone'
    },
    {
        label: 'Age',
        fieldName: 'Age__c',
        type: 'number'
    },
    {
        label: 'Years of Experience',
        fieldName: 'Years_of_Experience__c',
        type: 'number'
    },
    {
        label: 'Advisor Status',
        fieldName: 'Advisor_Status__c',
        type: 'text'
    }
];

export default class ContactSearch extends LightningElement {

    searchKey = '';
    contacts = [];
    columns = COLUMNS;
    noRecords = false;

    // Handles input change
    handleChange(event) {
        this.searchKey = event.target.value;
    }

    // Handles search button click
    handleSearch() {

        // Prevent empty search
        if (!this.searchKey || this.searchKey.trim() === '') {
            this.contacts = [];
            this.noRecords = false;
            return;
        }

        searchContacts({ searchKey: this.searchKey })
            .then(result => {
                this.contacts = result;

                if (result.length > 0) {
                    this.noRecords = false;
                } else {
                    this.noRecords = true;
                }
            })
            .catch(error => {
                console.error('Error searching contacts:', error);

                this.contacts = [];
                this.noRecords = true;
            });
    }
}