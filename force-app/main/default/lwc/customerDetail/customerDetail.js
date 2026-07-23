import { LightningElement, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import getCustomerDetail from '@salesforce/apex/MyCustomersController.getCustomerDetail';

export default class CustomerDetail extends LightningElement {
    recordId;
    detail;
    error;
    isLoading = true;

    // Reads ?recordId=xxx (set by NavigationMixin state in myCustomers.js)
    // from the current Experience Site page URL
   @wire(CurrentPageReference)
getPageRef(pageRef) {
    if (pageRef && pageRef.state && pageRef.state.c__recordId) {
        this.recordId = pageRef.state.c__recordId;
    }
}

    @wire(getCustomerDetail, { accountId: '$recordId' })
    wiredDetail({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.detail = data;
            this.error = undefined;
        } else if (error) {
            this.error = this.reduceError(error);
            this.detail = undefined;
        }
    }

    get hasDetail() {
        return !!this.detail;
    }

    reduceError(error) {
        if (error && error.body && error.body.message) {
            return error.body.message;
        }
        return 'Unknown error loading customer detail.';
    }
}