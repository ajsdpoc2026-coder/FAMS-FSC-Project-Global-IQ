import { LightningElement } from 'lwc';

import getApplicantDetails from '@salesforce/apex/ApplicantController.getApplicantDetails';
import getApplicationDetails from '@salesforce/apex/ApplicantController.getApplicationDetails';
import updateApplication from '@salesforce/apex/ApplicantController.updateApplication';
import approveApplication from '@salesforce/apex/ApplicantController.approveApplication';
import rejectApplication from '@salesforce/apex/ApplicantController.rejectApplication';

export default class ApplicantReview extends LightningElement {

    applicantId;
    applicationId;

    applicant = {};
    application = {};

    approvedCoverage;
    premium;
    effectiveDate;
    expiryDate;
    advisorNotes;
    commissionPercentage;
    commissionAmount;

    loading = false;

    connectedCallback() {

        const url = new URL(window.location.href);

        this.applicationId = url.searchParams.get('applicationId');
        this.applicantId = url.searchParams.get('applicantId');

        this.loadApplicant();
        this.loadApplication();

    }

    loadApplicant() {

        getApplicantDetails({
            applicantId: this.applicantId
        })

        .then(result => {

            this.applicant = result;

        })

        .catch(error => {

            console.error(error);

        });

    }

    loadApplication() {

        getApplicationDetails({
            applicationId: this.applicationId
        })

        .then(result => {

            this.application = result;

            this.approvedCoverage = result.Approved_Coverage__c;
            this.premium = result.Premium__c;
            this.effectiveDate = result.Policy_Effective_Date__c;
            this.expiryDate = result.Policy_Expiry_Date__c;
            this.advisorNotes = result.Advisor_Notes__c;
            this.commissionPercentage = result.Commission_Percentage__c;
            this.commissionAmount = result.Commission_Amount__c;

        })

        .catch(error => {

            console.error(error);

        });

    }

    handleCoverage(event) {

        this.approvedCoverage = event.target.value;

    }

    handlePremium(event) {

        this.premium = event.target.value;

    }

    handleEffectiveDate(event) {

        this.effectiveDate = event.target.value;

    }

    handleExpiryDate(event) {

        this.expiryDate = event.target.value;

    }

    handleNotes(event) {

        this.advisorNotes = event.target.value;

    }

    handleCommissionPercentage(event) {

        this.commissionPercentage = event.target.value;

    }

    handleCommissionAmount(event) {

        this.commissionAmount = event.target.value;

    }

    handleApprove() {

        this.loading = true;

        updateApplication({

            applicationId: this.applicationId,
            approvedCoverage: this.approvedCoverage,
            premium: this.premium,
            effectiveDate: this.effectiveDate,
            expiryDate: this.expiryDate,
            commissionPercentage: this.commissionPercentage,
            commissionAmount: this.commissionAmount,
            advisorNotes: this.advisorNotes

        })

        .then(() => {

            return approveApplication({

                applicationId: this.applicationId

            });

        })

        .then(() => {

            this.loading = false;

            alert('Application Approved Successfully');

            window.location.href = '/my-applicants';

        })

        .catch(error => {

            this.loading = false;

            alert(error.body.message);

            console.error(error);

        });

    }

    handleReject() {

        this.loading = true;

        rejectApplication({

            applicationId: this.applicationId,
            remarks: this.advisorNotes

        })

        .then(() => {

            this.loading = false;

            alert('Application Rejected Successfully');

            window.location.href = '/my-applicants';

        })

        .catch(error => {

            this.loading = false;

            alert(error.body.message);

            console.error(error);

        });

    }

}