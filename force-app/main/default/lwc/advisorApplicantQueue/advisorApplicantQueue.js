import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import getMyApplicants from '@salesforce/apex/CustomerInsuranceReviewController.getMyApplicants';

import USER_ID from '@salesforce/user/Id';

export default class AdvisorApplicantQueue extends NavigationMixin(LightningElement) {

    @track applicants = [];

    @track error;

    connectedCallback() {
        this.loadApplicants();
    }

    loadApplicants() {

        getMyApplicants()

        .then(result => {

            this.applicants = result;

            this.error = undefined;

        })

        .catch(error => {

            this.error = error;

            this.applicants = [];

            console.error(error);

        });

    }

    handleView(event) {

        const recordId = event.target.dataset.id;

        this[NavigationMixin.Navigate]({

            type: 'comm__namedPage',

            attributes: {

                name: 'Applicant_Detail__c'

            },

            state: {

                recordId: recordId

            }

        });

    }

}