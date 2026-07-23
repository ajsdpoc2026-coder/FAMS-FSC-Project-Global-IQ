import { LightningElement, track } from 'lwc';
import Toast from 'lightning/toast';
import submitApplication from '@salesforce/apex/ApplicationFormController.submitApplication';
import getEligibleAdvisors from '@salesforce/apex/ApplicationFormController.getEligibleAdvisors';

export default class ApplicationForm extends LightningElement {

    @track isLoading = false;

    @track advisorOptions = [];
    selectedAdvisorId = '';

    today = new Date().toISOString().split('T')[0];

    @track customer = {
        First_Name__c: '',
        Last_Name__c: '',
        Date_of_Birth__c: '',
        Gender__c: '',
        Email__c: '',
        Mobile_Phone__c: '',
        SSN_Number__c: '',
        Marital_Status__c: '',

        Street__c: '',
        City__c: '',
        State__c: '',
        ZIP_Code__c: '',
        Country__c: 'United States',

        Government_ID_Type__c: '',
        Government_ID_Number__c: '',

        Employment_Status__c: '',
        Occupation__c: '',
        Annual_Income__c: '',
        Existing_Insurance__c: '',

        Insurance_Type__c: '',
        Financial_Advisor__c: '',
        Coverage_Amount__c: '',
        Policy_Term__c: '',
        Preferred_Start_Date__c: '',

        Beneficiary_Name__c: '',
        Beneficiary_Relationship__c: '',
        Beneficiary_Phone__c: ''
    };

    // ================= Picklists =================

    genderOptions = [
        { label: 'Male', value: 'Male' },
        { label: 'Female', value: 'Female' },
        { label: 'Non-Binary', value: 'Non-Binary' },
        { label: 'Prefer Not to Say', value: 'Prefer Not to Say' }
    ];

    maritalOptions = [
        { label: 'Single', value: 'Single' },
        { label: 'Married', value: 'Married' },
        { label: 'Divorced', value: 'Divorced' },
        { label: 'Widowed', value: 'Widowed' }
    ];

    governmentOptions = [
        { label: "Driver's License", value: "Driver's License" },
        { label: 'Passport', value: 'Passport' }
    ];

    employmentOptions = [
        { label: 'Employed', value: 'Employed' },
        { label: 'Self-Employed', value: 'Self-Employed' },
        { label: 'Unemployed', value: 'Unemployed' },
        { label: 'Retired', value: 'Retired' },
        { label: 'Student', value: 'Student' }
    ];

    existingInsuranceOptions = [
        { label: 'Yes', value: 'Yes' },
        { label: 'No', value: 'No' }
    ];

    insuranceOptions = [
        { label: 'Life Insurance', value: 'Life Insurance' },
        { label: 'Health Insurance', value: 'Health Insurance' },
        { label: 'Auto Insurance', value: 'Auto Insurance' },
        { label: 'Home Insurance', value: 'Home Insurance' },
        { label: 'Travel Insurance', value: 'Travel Insurance' }
    ];

    policyOptions = [
        { label: '10 Years', value: '10 Years' },
        { label: '15 Years', value: '15 Years' },
        { label: '20 Years', value: '20 Years' },
        { label: '30 Years', value: '30 Years' },
        { label: 'Lifetime', value: 'Lifetime' }
    ];

    relationshipOptions = [
        { label: 'Spouse', value: 'Spouse' },
        { label: 'Child', value: 'Child' },
        { label: 'Parent', value: 'Parent' },
        { label: 'Sibling', value: 'Sibling' },
        { label: 'Domestic Partner', value: 'Domestic Partner' },
        { label: 'Trust', value: 'Trust' },
        { label: 'Estate', value: 'Estate' },
        { label: 'Other', value: 'Other' }
    ];

    countryOptions = [
        { label: 'United States', value: 'United States' },
        { label: 'Canada', value: 'Canada' },
        { label: 'Mexico', value: 'Mexico' },
        { label: 'United Kingdom', value: 'United Kingdom' },
        { label: 'Australia', value: 'Australia' },
        { label: 'India', value: 'India' }
    ];

    stateOptions = [
        { label: 'Alabama', value: 'Alabama' },
        { label: 'Alaska', value: 'Alaska' },
        { label: 'Arizona', value: 'Arizona' },
        { label: 'Arkansas', value: 'Arkansas' },
        { label: 'California', value: 'California' },
        { label: 'Colorado', value: 'Colorado' },
        { label: 'Connecticut', value: 'Connecticut' },
        { label: 'Delaware', value: 'Delaware' },
        { label: 'Florida', value: 'Florida' },
        { label: 'Georgia', value: 'Georgia' },
        { label: 'Illinois', value: 'Illinois' },
        { label: 'Indiana', value: 'Indiana' },
        { label: 'Kansas', value: 'Kansas' },
        { label: 'Kentucky', value: 'Kentucky' },
        { label: 'Louisiana', value: 'Louisiana' },
        { label: 'Maryland', value: 'Maryland' },
        { label: 'Massachusetts', value: 'Massachusetts' },
        { label: 'Michigan', value: 'Michigan' },
        { label: 'Minnesota', value: 'Minnesota' },
        { label: 'Mississippi', value: 'Mississippi' },
        { label: 'Missouri', value: 'Missouri' },
        { label: 'Nevada', value: 'Nevada' },
        { label: 'New Jersey', value: 'New Jersey' },
        { label: 'New Mexico', value: 'New Mexico' },
        { label: 'New York', value: 'New York' },
        { label: 'North Carolina', value: 'North Carolina' },
        { label: 'Ohio', value: 'Ohio' },
        { label: 'Oklahoma', value: 'Oklahoma' },
        { label: 'Oregon', value: 'Oregon' },
        { label: 'Pennsylvania', value: 'Pennsylvania' },
        { label: 'South Carolina', value: 'South Carolina' },
        { label: 'Tennessee', value: 'Tennessee' },
        { label: 'Texas', value: 'Texas' },
        { label: 'Utah', value: 'Utah' },
        { label: 'Virginia', value: 'Virginia' },
        { label: 'Washington', value: 'Washington' },
        { label: 'Wisconsin', value: 'Wisconsin' },
        { label: 'Wyoming', value: 'Wyoming' }
    ];

    // ================= Handle Change =================

    handleChange(event) {

        const field = event.target.dataset.field;

        this.customer[field] = event.target.value;

        if (field === 'Insurance_Type__c') {
            this.loadEligibleAdvisors(this.customer.Insurance_Type__c);
        }
    }

    // ================= Load Eligible Advisors =================

    loadEligibleAdvisors(insuranceType) {

        if (!insuranceType) {
            this.advisorOptions = [];
            return;
        }

        getEligibleAdvisors({ insuranceType })
            .then(result => {

                this.advisorOptions = result.map(item => {
                    return {
                        label: item.contactName,
                        value: item.contactId
                    };
                });

            })
            .catch(error => {
                console.error(error);
                this.advisorOptions = [];
                this.showToast(
                    'Error',
                    'Unable to load Financial Advisors.',
                    'error'
                );
            });

    }

    handleAdvisor(event) {

        this.selectedAdvisorId = event.detail.value;

        this.customer.Financial_Advisor__c = this.selectedAdvisorId;

    }

    // ================= Validation =================

    validateForm() {

        const inputs = this.template.querySelectorAll(
            'lightning-input, lightning-combobox, lightning-textarea'
        );

        let isValid = true;

        inputs.forEach(input => {

            if (!input.reportValidity()) {
                isValid = false;
            }

        });

        if (!isValid) {

            this.showToast(
                'Error',
                'Please fill all mandatory fields.',
                'error'
            );

            return false;
        }

        return true;
    }

    // ================= Submit =================

    submitApplication() {

        if (!this.validateForm()) {
            return;
        }

        this.isLoading = true;

        submitApplication({
            customer: this.customer
        })

        .then(() => {

            this.showToast(
                'Success',
                'Your application has been submitted successfully.',
                'success'
            );

            this.resetForm();

        })

        .catch(error => {

            console.error(error);

            this.showToast(
                'Error',
                error.body?.message || 'Something went wrong.',
                'error'
            );

        })

        .finally(() => {

            this.isLoading = false;

        });

    }

    // ================= Reset =================

    resetForm() {

        this.customer = {

            First_Name__c: '',
            Last_Name__c: '',
            Date_of_Birth__c: '',
            Gender__c: '',
            Email__c: '',
            Mobile_Phone__c: '',
            SSN_Number__c: '',
            Marital_Status__c: '',

            Street__c: '',
            City__c: '',
            State__c: '',
            ZIP_Code__c: '',
            Country__c: 'United States',

            Government_ID_Type__c: '',
            Government_ID_Number__c: '',

            Employment_Status__c: '',
            Occupation__c: '',
            Annual_Income__c: '',
            Existing_Insurance__c: '',

            Insurance_Type__c: '',
            Financial_Advisor__c: '',
            Coverage_Amount__c: '',
            Policy_Term__c: '',
            Preferred_Start_Date__c: '',

            Beneficiary_Name__c: '',
            Beneficiary_Relationship__c: '',
            Beneficiary_Phone__c: ''

        };

        this.selectedAdvisorId = '';
        this.advisorOptions = [];
    }

    // ================= Toast =================

    showToast(title, message, variant) {

        Toast.show({
            label: title,
            message: message,
            variant: variant
        }, this);

    }

}