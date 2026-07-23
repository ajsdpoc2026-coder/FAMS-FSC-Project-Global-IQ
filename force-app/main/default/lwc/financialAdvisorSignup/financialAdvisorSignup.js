import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import Toast from 'lightning/toast';
import ToastContainer from 'lightning/toastContainer';

import registerAdvisor from '@salesforce/apex/FinancialAdvisorSignupController.registerAdvisor';
import validateLicense from '@salesforce/apex/LicenseValidationController.validateLicense';

const MOBILE_PATTERN = /^\d{10,15}$/;

export default class FinancialAdvisorSignup extends NavigationMixin(LightningElement) {
    @track advisor = {};

    password = '';
    confirmPassword = '';
    agree = false;

    licenseFileName = '';
    licenseBase64 = '';

    identityFileName = '';
    identityBase64 = '';

    issuingAuthorityOptions = [
        { label: 'FINRA', value: 'FINRA' },
        { label: 'SEC', value: 'SEC' }
    ];

    countryOptions = [
        { label: 'United States', value: 'United States' },
        { label: 'Canada', value: 'Canada' },
        { label: 'United Kingdom', value: 'United Kingdom' },
        { label: 'Australia', value: 'Australia' }
    ];

    locationOptions = [
        { label: 'Alabama', value: 'Alabama' },
        { label: 'Alaska', value: 'Alaska' },
        { label: 'Arizona', value: 'Arizona' },
        { label: 'California', value: 'California' },
        { label: 'Florida', value: 'Florida' },
        { label: 'Georgia', value: 'Georgia' },
        { label: 'New York', value: 'New York' },
        { label: 'Texas', value: 'Texas' }
    ];

    connectedCallback() {
        const container = ToastContainer.instance();
        container.maxToasts = 5;
        container.toastPosition = 'top-center';
    }

    get maxDob() {
        const today = new Date();
        const adultDate = new Date(today.getFullYear() - 18, today.getMonth(), today.getDate());
        return this.formatDate(adultDate);
    }

    showToast(label, message, variant) {
        Toast.show({
            label,
            message,
            variant
        });
    }

    handleChange(event) {
        const fieldMap = {
            firstName: 'First_Name__c',
            lastName: 'Last_Name__c',
            email: 'Email__c',
            phone: 'Phone__c',
            mobilePhone: 'Mobile_Phone__c',
            dob: 'Date_of_Birth__c',
            ssn: 'SSN_Number__c',
            experience: 'Years_of_Experience__c',
            zipCode: 'Zip_Code__c',
            country: 'Country__c',
            state: 'States__c',
            licenseNumber: 'License_Number__c',
            issuingAuthority: 'Issuing_Authority__c'
        };

        const apiName = fieldMap[event.target.name];

        if (!apiName) {
            return;
        }

        let value = event.target.value;

        if (event.target.name === 'mobilePhone') {
            value = value ? value.replace(/\D/g, '') : '';
            event.target.value = value;
        }

        this.advisor = {
            ...this.advisor,
            [apiName]: value
        };
    }

    handlePassword(event) {
        this.password = event.target.value;
    }

    handleConfirmPassword(event) {
        this.confirmPassword = event.target.value;
    }

    handleAgree(event) {
        this.agree = event.target.checked;
    }

    handleLicenseUpload(event) {
        const file = event.target.files[0];

        if (!file || !this.validateFile(file)) {
            return;
        }

        this.licenseFileName = file.name;

        this.convertToBase64(file)
            .then(result => {
                this.licenseBase64 = result;
            })
            .catch(error => {
                console.error('License file error:', error);
                this.showToast('Error', 'Unable to read License document.', 'error');
            });
    }

    handleIdentityUpload(event) {
        const file = event.target.files[0];

        if (!file || !this.validateFile(file)) {
            return;
        }

        this.identityFileName = file.name;

        this.convertToBase64(file)
            .then(result => {
                this.identityBase64 = result;
            })
            .catch(error => {
                console.error('Identity file error:', error);
                this.showToast('Error', 'Unable to read Identity document.', 'error');
            });
    }

    validateFile(file) {
        const allowedTypes = ['pdf', 'png', 'jpg', 'jpeg'];
        const extension = file.name.split('.').pop().toLowerCase();

        if (!allowedTypes.includes(extension)) {
            this.showToast('Error', 'Only PDF, PNG, JPG and JPEG files are allowed.', 'error');
            return false;
        }

        if (file.size > 5242880) {
            this.showToast('Error', 'Maximum file size is 5 MB.', 'error');
            return false;
        }

        return true;
    }

    convertToBase64(file) {
        return new Promise((resolve, reject) => {
            const reader = new FileReader();

            reader.onload = () => {
                resolve(reader.result.split(',')[1]);
            };

            reader.onerror = error => {
                reject(error);
            };

            reader.readAsDataURL(file);
        });
    }

    validateForm() {
        let valid = true;

        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');

        inputs.forEach(input => {
            input.setCustomValidity('');

            if (input.name === 'mobilePhone' && !this.validateMobilePhone(input)) {
                valid = false;
            }

            if (input.name === 'dob' && !this.validateDateOfBirth(input)) {
                valid = false;
            }

            if (!input.checkValidity()) {
                input.reportValidity();
                valid = false;
            }
        });

        if (!valid) {
            this.showToast('Error', 'Please complete all required fields with valid values.', 'error');
            return false;
        }

        if (this.password !== this.confirmPassword) {
            this.showToast('Error', 'Password and Confirm Password do not match.', 'error');
            return false;
        }

        if (!this.agree) {
            this.showToast('Error', 'Please accept the Terms and Conditions.', 'error');
            return false;
        }

        if (!this.licenseBase64) {
            this.showToast('Error', 'Please upload the License document.', 'error');
            return false;
        }

        if (!this.identityBase64) {
            this.showToast('Error', 'Please upload the Identity Proof.', 'error');
            return false;
        }

        return true;
    }

    validateMobilePhone(input) {
        const mobilePhone = input.value;

        if (!mobilePhone || MOBILE_PATTERN.test(mobilePhone)) {
            return true;
        }

        input.setCustomValidity('Mobile Phone must contain only numbers and be 10 to 15 digits long.');
        input.reportValidity();
        return false;
    }

    validateDateOfBirth(input) {
        if (!input.value) {
            return true;
        }

        const selectedDate = this.parseDate(input.value);
        const today = this.parseDate(this.formatDate(new Date()));
        const adultDate = this.parseDate(this.maxDob);

        if (selectedDate > today) {
            input.setCustomValidity('Date of Birth cannot be a future date.');
            input.reportValidity();
            return false;
        }

        if (selectedDate > adultDate) {
            input.setCustomValidity('Advisor must be at least 18 years old.');
            input.reportValidity();
            return false;
        }

        return true;
    }

    parseDate(value) {
        const [year, month, day] = value.split('-').map(Number);
        return new Date(year, month - 1, day);
    }

    formatDate(date) {
        const year = date.getFullYear();
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const day = String(date.getDate()).padStart(2, '0');
        return `${year}-${month}-${day}`;
    }

    async registerAdvisor() {
        if (!this.validateForm()) {
            return;
        }

        try {
            console.log('Validating License...');

            const isValid = await validateLicense({
                licenseNumber: this.advisor.License_Number__c,
                issuingAuthority: this.advisor.Issuing_Authority__c
            });

            if (!isValid) {
                this.showToast('Error', 'Invalid license information.', 'error');
                return;
            }

            this.advisor = {
                ...this.advisor,
                Password__c: this.password,
                Confirm_Password__c: this.confirmPassword,
                Application_Status__c: 'Submitted',
                License_Verification_Status__c: 'Pending',
                Document_Verification_Status__c: 'Pending',
                Background_Verification_Status__c: 'Pending'
            };

            const advisorId = await registerAdvisor({
                advisor: this.advisor,
                licenseFileName: this.licenseFileName,
                licenseBase64: this.licenseBase64,
                identityFileName: this.identityFileName,
                identityBase64: this.identityBase64
            });

            console.log('Advisor Created:', advisorId);

            this.showToast('Success', 'Registration Successful.', 'success');
            this.resetForm();

            setTimeout(() => {
                this.navigateToLogin();
            }, 2000);
        } catch (error) {
            console.error('Registration Error:', JSON.stringify(error));

            let message = 'Registration Failed.';

            if (Array.isArray(error?.body)) {
                message = error.body.map(e => e.message).join(', ');
            } else if (error?.body?.message) {
                message = error.body.message;
            } else if (error?.body?.pageErrors?.length) {
                message = error.body.pageErrors.map(e => e.message).join(', ');
            } else if (error?.message) {
                message = error.message;
            }

            this.showToast('Error', message, 'error');
        }
    }

    resetForm() {
        this.advisor = {};
        this.password = '';
        this.confirmPassword = '';
        this.agree = false;
        this.licenseFileName = '';
        this.licenseBase64 = '';
        this.identityFileName = '';
        this.identityBase64 = '';

        const inputs = this.template.querySelectorAll('lightning-input, lightning-combobox');

        inputs.forEach(element => {
            element.setCustomValidity('');

            if (element.type === 'checkbox') {
                element.checked = false;
            } else {
                element.value = null;
            }
        });
    }

    navigateToLogin() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'loginPage__c'
            }
        });
    }
}