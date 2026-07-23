import { LightningElement, track } from 'lwc';
import getAdvisorApplication from '@salesforce/apex/AdvisorDashboardController.getAdvisorApplication';

export default class AdvisorDashboard extends LightningElement {

    @track advisor;
    @track error;
    email;

    connectedCallback() {
        this.email = sessionStorage.getItem('advisorEmail');

        if (this.email) {
            this.loadAdvisorDetails();
        }
    }

    loadAdvisorDetails() {
        getAdvisorApplication({ email: this.email })
            .then(result => {
                this.advisor = result;
                this.error = undefined;
            })
            .catch(error => {
                this.error = error;
                this.advisor = undefined;
                console.error(error);
            });
    }
}