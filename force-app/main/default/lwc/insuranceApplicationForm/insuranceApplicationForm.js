import { LightningElement } from 'lwc';

import submitApplication from '@salesforce/apex/ApplicationFormController.submitApplication';
import getEligibleAdvisors from '@salesforce/apex/ApplicationFormController.getEligibleAdvisors';

export default class ApplicationForm extends LightningElement {

    applicant = {};
    application = {};
    advisorOptions = [];
    selectedAdvisorId;

    /*
    ============================================
    Custom Toast State (LWR-safe replacement
    for lightning/platformShowToastEvent)
    ============================================
    */
    isToastVisible = false;
    toastTitle = '';
    toastMessage = '';
    toastVariant = 'success'; // success | error | warning | info
    toastTimeoutId;

    yesNo = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }
    ];

    genderOptions = [
        { label: 'Male', value: 'Male' },
        { label: 'Female', value: 'Female' },
        { label: 'Other', value: 'Other' },
        { label: 'Prefer not to say', value: 'Prefer not to say' }
    ];

    governmentOptions = [
        { label: 'Passport', value: 'Passport' },
        { label: "Driver's License", value: "Driver's License" }
    ];

    insuranceOptions = [
        { label: 'Life Insurance', value: 'Life Insurance' },
        { label: 'Health Insurance', value: 'Health Insurance' },
        { label: 'Auto Insurance', value: 'Auto Insurance' },
        { label: 'Home Insurance', value: 'Home Insurance' },
        { label: 'Travel Insurance', value: 'Travel Insurance' }
    ];

    handleChange(event) {
        const field = event.target.dataset.field;

        this.applicant = {
            ...this.applicant,
            [field]: event.target.value
        };
    }

    /*
    ============================================
    Insurance Type Changed
    ============================================
    */
    handleApplicationChange(event) {
        const field = event.target.dataset.field;
        const value = event.target.value;

        this.application = {
            ...this.application,
            [field]: value
        };

        if (field === 'Insurance_Type__c') {
            this.loadEligibleAdvisors(value);
        }
    }

    /*
    ============================================
    Load Eligible Advisors
    ============================================
    */
    loadEligibleAdvisors(insuranceType) {
        console.log('===== Requesting advisors for insuranceType:', insuranceType);

        getEligibleAdvisors({
            insuranceType: insuranceType
        })
        .then(result => {
            console.log('===== getEligibleAdvisors RAW RESULT =====');
            console.log(JSON.stringify(result, null, 2));

            this.advisorOptions = (result || []).map(item => {
                return {
                    label: item.contactName,
                    value: item.contactId
                };
            });

            console.log('===== advisorOptions built =====', JSON.stringify(this.advisorOptions));
        })
        .catch(error => {
            this.logAndShowError(error, 'Unable to fetch eligible advisors.');
        });
    }

    /*
    ============================================
    Advisor Selected
    ============================================
    */
    handleAdvisor(event) {
        this.selectedAdvisorId = event.detail.value;
    }

    /*
    ============================================
    Submit
    ============================================
    */
    submit() {
        if (!this.selectedAdvisorId) {
            this.showToast(
                'Error',
                'Please select a Financial Advisor.',
                'error'
            );
            return;
        }

        submitApplication({
            applicant: this.applicant,
            applicationForm: this.application,
            advisorId: this.selectedAdvisorId
        })
        .then(() => {
            this.showToast(
                'Success',
                'Application submitted successfully.',
                'success'
            );
            this.resetForm();
        })
        .catch(error => {
            this.logAndShowError(error, 'Unable to submit application.');
        });
    }

    /*
    ============================================
    Central error parser + logger
    Handles every shape an Apex/LDS error can take:
    - AuraHandledException  -> error.body.message
    - Page-level errors     -> error.body.pageErrors
    - Field-level errors    -> error.body.fieldErrors
    - Record-editor style   -> error.body.output.errors
    - Plain JS error        -> error.message
    ============================================
    */
    logAndShowError(error, fallbackMessage) {

        // Always log the raw error so it can be inspected in DevTools console
        console.error('===== FULL ERROR =====');
        console.error(error);
        try {
            console.error(JSON.stringify(error, null, 2));
        } catch (e) {
            console.error('Error could not be stringified:', e);
        }

        let message = fallbackMessage || 'Unknown Error';

        if (error?.body?.message) {
            message = error.body.message;
        } else if (error?.body?.pageErrors?.length) {
            message = error.body.pageErrors.map(e => e.message).join(', ');
        } else if (error?.body?.fieldErrors && Object.keys(error.body.fieldErrors).length) {
            message = Object.values(error.body.fieldErrors)
                .flat()
                .map(e => e.message)
                .join(', ');
        } else if (error?.body?.output?.errors?.length) {
            message = error.body.output.errors
                .map(e => e.message)
                .join(', ');
        } else if (typeof error?.body === 'string' && error.body) {
            message = error.body;
        } else if (error?.message) {
            message = error.message;
        }

        this.showToast('Error', message, 'error');
    }

    /*
    ============================================
    Reset Form
    ============================================
    */
    resetForm() {
        this.applicant = {};
        this.application = {};
        this.selectedAdvisorId = '';
        this.advisorOptions = [];

        // Reset visible field values on already-rendered inputs
        this.template.querySelectorAll('lightning-input, lightning-combobox')
            .forEach(field => {
                field.value = '';
            });
    }

    /*
    ============================================
    Custom Toast (works inside LWR / Experience
    Cloud sites, unlike ShowToastEvent)
    ============================================
    */
    showToast(title, message, variant) {
        if (this.toastTimeoutId) {
            clearTimeout(this.toastTimeoutId);
        }

        this.toastTitle = title;
        this.toastMessage = message;
        this.toastVariant = variant;
        this.isToastVisible = true;

        this.toastTimeoutId = setTimeout(() => {
            this.isToastVisible = false;
        }, 6000);
    }

    closeToast() {
        if (this.toastTimeoutId) {
            clearTimeout(this.toastTimeoutId);
        }
        this.isToastVisible = false;
    }

    get toastClass() {
        return 'custom-toast toast-' + this.toastVariant;
    }

    get toastIcon() {
        switch (this.toastVariant) {
            case 'success':
                return 'utility:success';
            case 'error':
                return 'utility:error';
            case 'warning':
                return 'utility:warning';
            default:
                return 'utility:info';
        }
    }
}