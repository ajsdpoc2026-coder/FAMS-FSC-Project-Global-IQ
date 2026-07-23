import { LightningElement, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

import Toast from 'lightning/toast';
import ToastContainer from 'lightning/toastContainer';

import getAdvisorDetails from '@salesforce/apex/DashboardController.getAdvisorDetails';
import getAdvisorFiles from '@salesforce/apex/DashboardController.getAdvisorFiles';
import reUploadDocument from '@salesforce/apex/DashboardController.reUploadDocument';

export default class Dashboard extends NavigationMixin(LightningElement) {

    @track advisor = {};

    @track files = [];

    @track selectedFileName = '';

    selectedBase64 = '';

    connectedCallback() {

        const container = ToastContainer.instance();
        container.maxToasts = 5;
        container.toastPosition = 'top-center';

        this.loadAdvisor();

    }

    loadAdvisor() {

        const advisorId = sessionStorage.getItem('advisorId');

        if (!advisorId) {

            this.logout();
            return;

        }

        getAdvisorDetails({
            advisorId: advisorId
        })

        .then(result => {

            this.advisor = result;

            return getAdvisorFiles({
                advisorId: advisorId
            });

        })

        .then(result => {

            this.files = result.map(file => {

                const extension = file.FileExtension
                    ? file.FileExtension.toLowerCase()
                    : '';

                return {

                    ...file,

                    previewUrl:
                        '/sfc/servlet.shepherd/document/download/' +
                        file.ContentDocumentId,

                    isImage:
                        extension === 'png' ||
                        extension === 'jpg' ||
                        extension === 'jpeg',

                    isPdf:
                        extension === 'pdf'

                };

            });

        })

        .catch(error => {

            console.error('Dashboard Error', error);

            this.showToast(
                'Error',
                'Unable to load dashboard.',
                'error'
            );

        });

    }

    get allowReUpload() {

        return this.advisor.Application_Status__c === 'Reupload Required';

    }

    showToast(label, message, variant) {

        Toast.show({

            label,
            message,
            variant

        });

    }

    logout() {

        sessionStorage.clear();

        this[NavigationMixin.Navigate]({

            type: 'comm__namedPage',

            attributes: {

                name: 'loginPage__c'

            }

        });

    }

        //====================================================
    // Handle File Selection
    //====================================================

    handleFileUpload(event) {

        const file = event.target.files[0];

        if (!file) {
            return;
        }

        if (!this.validateFile(file)) {
            return;
        }

        this.selectedFileName = file.name;

        this.convertToBase64(file)

            .then(result => {

                this.selectedBase64 = result;

            })

            .catch(error => {

                console.error('File Read Error', error);

                this.showToast(
                    'Error',
                    'Unable to read selected file.',
                    'error'
                );

            });

    }

    //====================================================
    // Validate File
    //====================================================

    validateFile(file) {

        const allowedExtensions = [
            'pdf',
            'png',
            'jpg',
            'jpeg'
        ];

        const extension =
            file.name.split('.').pop().toLowerCase();

        if (!allowedExtensions.includes(extension)) {

            this.showToast(
                'Error',
                'Only PDF, PNG, JPG and JPEG files are allowed.',
                'error'
            );

            return false;

        }

        if (file.size > 5242880) {

            this.showToast(
                'Error',
                'Maximum file size is 5 MB.',
                'error'
            );

            return false;

        }

        return true;

    }

    //====================================================
    // Convert File To Base64
    //====================================================

    convertToBase64(file) {

        return new Promise((resolve, reject) => {

            const reader = new FileReader();

            reader.onload = () => {

                resolve(
                    reader.result.split(',')[1]
                );

            };

            reader.onerror = error => {

                reject(error);

            };

            reader.readAsDataURL(file);

        });

    }

        //====================================================
    // Re-upload Document
    //====================================================

    handleReUpload() {

        if (!this.selectedBase64) {

            this.showToast(
                'Error',
                'Please select a document first.',
                'error'
            );

            return;

        }

        reUploadDocument({

            advisorId: this.advisor.Id,
            fileName: this.selectedFileName,
            base64Data: this.selectedBase64

        })

        .then(() => {

            this.showToast(
                'Success',
                'Document uploaded successfully.',
                'success'
            );

            this.selectedFileName = '';
            this.selectedBase64 = '';

            const input = this.template.querySelector(
                'input[type="file"]'
            );

            if (input) {
                input.value = null;
            }

            this.loadAdvisor();

        })

        .catch(error => {

            console.error(error);

            let message = 'Unable to upload document.';

            if (error?.body?.message) {
                message = error.body.message;
            }

            this.showToast(
                'Error',
                message,
                'error'
            );

        });

    }

}