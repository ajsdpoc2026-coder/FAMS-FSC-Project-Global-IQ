import { LightningElement } from 'lwc';
import getMyApplicants from '@salesforce/apex/ApplicantController.getMyApplicants';

const columns = [

    {
        label: 'Applicant Name',
        fieldName: 'applicantName'
    },

    {
        label: 'Insurance Type',
        fieldName: 'insuranceType'
    },

    {
        label: 'Requested Coverage',
        fieldName: 'requestedCoverage',
        type: 'currency'
    },

    {
        label: 'Status',
        fieldName: 'applicationStatus'
    },

    {
        type: 'button',
        typeAttributes: {
            label: 'View',
            name: 'view',
            variant: 'brand'
        }
    }

];

export default class MyApplicants extends LightningElement {

    columns = columns;

    applications = [];

    error;

    connectedCallback() {

        this.loadApplicants();

    }

    loadApplicants() {

        getMyApplicants()

        .then(result => {

            this.applications = result;

            this.error = undefined;

        })

       .catch(error => {

    console.error('Apex Error:', error);

    if (error.body && error.body.message) {
        this.error = error.body.message;
    } else {
        this.error = JSON.stringify(error);
    }

});
    }

    handleRowAction(event) {

        const row = event.detail.row;

window.location.href =
    '/Applicant_Detail__c'
    + '?applicationId=' + row.applicationId
    + '&applicantId=' + row.applicantId;

    }

}