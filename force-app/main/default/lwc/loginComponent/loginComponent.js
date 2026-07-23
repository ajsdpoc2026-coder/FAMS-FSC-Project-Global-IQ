import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import loginAdvisor from '@salesforce/apex/LoginOtpController.loginAdvisor';
import verifyOtp from '@salesforce/apex/LoginOtpController.verifyOtp';
import resendOtp from '@salesforce/apex/LoginOtpController.resendOtp';

export default class LoginComponent extends NavigationMixin(LightningElement) {
    email = '';
    password = '';
    otp = '';

    showOtpScreen = false;
    isLoading = false;

    showMessage = false;
    message = '';
    messageType = '';

    get messageClass() {
        return this.messageType === 'success'
            ? 'custom-toast success'
            : 'custom-toast error';
    }

    handleChange(event) {
        this[event.target.name] = event.target.value;
    }

    handleOtpChange(event) {
        this.otp = event.target.value;
    }

    closeMessage() {
        this.showMessage = false;
    }

    showToast(message, type) {
        this.message = message;
        this.messageType = type;
        this.showMessage = true;

        setTimeout(() => {
            this.showMessage = false;
        }, 4000);
    }

    handleLogin() {
        this.isLoading = true;

        loginAdvisor({
            email: this.email,
            password: this.password
        })
            .then((result) => {
                if (result.success) {
                    this.showToast(result.message, 'success');

                    if (result.advisorId) {
                        sessionStorage.setItem('advisorId', result.advisorId);
                    }

                    if (result.otpRequired) {
                        this.showOtpScreen = true;
                    } else {
                        this.navigateToDashboard();
                    }
                } else {
                    this.showToast(result.message, 'error');
                }
            })
            .catch((error) => {
                this.showToast(this.getErrorMessage(error), 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleVerifyOtp() {
        this.isLoading = true;

        verifyOtp({
            email: this.email,
            enteredOtp: this.otp
        })
            .then((result) => {
                if (result.success) {
                    this.showToast(result.message, 'success');

                    if (result.advisorId) {
                        sessionStorage.setItem('advisorId', result.advisorId);
                    }

                    this.navigateToDashboard();
                } else {
                    this.showToast(result.message, 'error');
                }
            })
            .catch((error) => {
                this.showToast(this.getErrorMessage(error), 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleResendOtp() {
        this.isLoading = true;

        resendOtp({
            email: this.email
        })
            .then((result) => {
                if (result.success) {
                    this.showToast(result.message, 'success');
                } else {
                    this.showToast(result.message, 'error');
                }
            })
            .catch((error) => {
                this.showToast(this.getErrorMessage(error), 'error');
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    handleRegister() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Signpage__c'
            }
        });
    }

    navigateToDashboard() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
                name: 'Dashboard__c'
            }
        });
    }

    getErrorMessage(error) {
        return error && error.body && error.body.message
            ? error.body.message
            : 'Something went wrong.';
    }
}