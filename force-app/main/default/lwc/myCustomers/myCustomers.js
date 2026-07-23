import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getMyCustomers from '@salesforce/apex/MyCustomersController.getMyCustomers';

// Change this to the API Name of your Experience Builder detail page
const DETAIL_PAGE_NAME = 'Customer_Detail__c';

export default class MyCustomers extends NavigationMixin(LightningElement) {
    customers;
    error;
    isLoading = true;

    @wire(getMyCustomers)
    wiredCustomers({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.customers = data;
            this.error = undefined;
        } else if (error) {
            this.error = this.reduceError(error);
            this.customers = undefined;
        }
    }

    get hasCustomers() {
        return this.customers && this.customers.length > 0;
    }

    get showEmpty() {
        return !this.isLoading && !this.hasCustomers && !this.error;
    }

    // Fires when the "View" button on a row is clicked
    handleView(event) {
    const accountId = event.currentTarget.dataset.id;

    this[NavigationMixin.Navigate]({
        type: 'comm__namedPage',
        attributes: {
            name: DETAIL_PAGE_NAME
        },
        state: {
    c__recordId: accountId
}
    });
}

    reduceError(error) {
        if (error && error.body && error.body.message) {
            return error.body.message;
        }
        return 'Unknown error loading customers.';
    }
}