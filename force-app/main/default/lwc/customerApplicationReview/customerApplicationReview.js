import { LightningElement, track } from 'lwc';

import getCustomerDetails from '@salesforce/apex/CustomerInsuranceReviewController.getCustomerDetails';
import updateAdvisorDecision from '@salesforce/apex/CustomerInsuranceReviewController.updateAdvisorDecision';
import approveCustomer from '@salesforce/apex/CustomerInsuranceReviewController.approveCustomer';
import rejectCustomer from '@salesforce/apex/CustomerInsuranceReviewController.rejectCustomer';

export default class CustomerApplicationReview extends LightningElement {

    @track customer = {};

    recordId;

    approvedCoverage;
    premiumAmount;
    effectiveDate;
    expirationDate;
    commissionPercentage;
    commissionAmount;
    underwritingNotes;

    connectedCallback() {

        const url = new URL(window.location.href);

        this.recordId = url.searchParams.get('recordId');

        console.log('Record Id : ', this.recordId);

        if (this.recordId) {
            this.loadCustomer();
        } else {
            alert('Record Id is null');
        }
    }

    loadCustomer() {

        getCustomerDetails({
            recordId: this.recordId
        })
        .then(result => {

            console.log('Customer Result:', result);

            this.customer = result;

            this.approvedCoverage = result.Approved_Coverage__c;
            this.premiumAmount = result.Premium_Amount__c;
            this.effectiveDate = result.Policy_Effective_Date__c;
            this.expirationDate = result.Policy_Expiration_Date__c;
            this.commissionPercentage = result.Commission__c;
            this.commissionAmount = result.Commission_Amount__c;
            this.underwritingNotes = result.Underwriting_Notes__c;

        })
        .catch(error => {

            console.error('Apex Error', error);

            alert(JSON.stringify(error));

        });

    }

    handleCoverage(event) {
        this.approvedCoverage = event.target.value;
    }

    handlePremium(event) {
        this.premiumAmount = event.target.value;
    }

    handleEffectiveDate(event) {
        this.effectiveDate = event.target.value;
    }

    handleExpirationDate(event) {
        this.expirationDate = event.target.value;
    }

    handleNotes(event) {
        this.underwritingNotes = event.target.value;
    }

    approveCustomer() {

        approveCustomer({
            recordId: this.recordId
        })
        .then(() => {

            alert('Customer Approved Successfully');

            window.history.back();

        })
        .catch(error => {

            console.error(error);

            alert(JSON.stringify(error));

        });

    }

    rejectCustomer() {

        const remarks = prompt('Enter Rejection Remarks');

        if (!remarks) {
            return;
        }

        rejectCustomer({

            recordId: this.recordId,
            remarks: remarks

        })
        .then(() => {

            alert('Customer Rejected Successfully');

            window.history.back();

        })
        .catch(error => {

            console.error(error);

            alert(JSON.stringify(error));

        });

    }

}