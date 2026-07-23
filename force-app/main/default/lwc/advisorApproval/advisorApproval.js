import { LightningElement, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
 
import getPendingRecords from '@salesforce/apex/AdvisorApprovalController.getPendingRecords';
import approveRecord from '@salesforce/apex/AdvisorApprovalController.approveRecord';
import rejectRecord from '@salesforce/apex/AdvisorApprovalController.rejectRecord';
import getDocumentId from '@salesforce/apex/AdvisorApprovalController.getDocumentId';
import getAdvisor from '@salesforce/apex/AdvisorApprovalController.getAdvisor';
import reuploadRecord from '@salesforce/apex/AdvisorApprovalController.reuploadRecord';
 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
 
export default class AdvisorApproval extends NavigationMixin(LightningElement) {
 
    advisorList = [];
    showRejectModal = false;

selectedRejectId;

rejectionReason = '';
    wiredResult;
 
    @wire(getPendingRecords)
    wiredAdvisors(result) {
        this.wiredResult = result;
 
        if (result.data) {
            this.advisorList = result.data;
        } else if (result.error) {
            console.error('Wire Error:', result.error);
        }
    }
 
// View Record Popup
// ===========================
 
showRecordModal = false;
selectedAdvisor = {};
 
viewRecord(event) {
 
    const recordId = event.currentTarget.dataset.id;
 
    getAdvisor({ advisorId: recordId })
 
        .then(result => {
 
            this.selectedAdvisor = result;
 
            this.showRecordModal = true;
 
        })
 
        .catch(error => {
 
            this.showError(error);
 
        });
 
}
 
closeRecordModal() {
 
    this.showRecordModal = false;
 
    this.selectedAdvisor = {};
 
}
// ===========================
// Approve Popup
// ===========================

showApproveModal = false;
selectedApproveId;

approvalComment = '';

showReUploadModal = false;
selectedReUploadId;
reUploadReason = '';

openApproveModal(event) {

    this.selectedApproveId = event.currentTarget.dataset.id;

    this.showApproveModal = true;

}

closeApproveModal() {

    this.showApproveModal = false;

    this.selectedApproveId = null;

}
handleApprovalComment(event) {

    this.approvalComment = event.target.value;

}

openReUploadModal(event) {

    this.selectedReUploadId = event.currentTarget.dataset.id;

    this.reUploadReason = '';

    this.showReUploadModal = true;

}

closeReUploadModal() {

    this.showReUploadModal = false;

    this.selectedReUploadId = null;

    this.reUploadReason = '';

}

handleReUploadReason(event) {

    this.reUploadReason = event.target.value;

}
    // View Uploaded Document
    viewDocument(event) {
 
        const advisorId = event.currentTarget.dataset.id;
 
        getDocumentId({ advisorId })
            .then(documentId => {
 
                if (documentId) {
 
                    this[NavigationMixin.Navigate]({
                        type: 'standard__namedPage',
                        attributes: {
                            pageName: 'filePreview'
                        },
                        state: {
                            selectedRecordId: documentId
                        }
                    });
 
                } else {
 
                    this.showToast(
                        'No Document',
                        'No document uploaded for this advisor.',
                        'warning'
                    );
 
                }
 
            })
            .catch(error => {
                this.showError(error);
            });
 
    }
 
    // Approve Advisor
   handleApprove() {

    if (!this.approvalComment) {

        this.showToast(
            'Error',
            'Please enter approval comment.',
            'error'
        );

        return;
    }

    approveRecord({
        recordId: this.selectedApproveId
    })

    .then(() => {

        this.showToast(
            'Success',
            'Member approved successfully.',
            'success'
        );

        this.closeApproveModal();

        return refreshApex(this.wiredResult);

    })

    .catch(error => {

        this.showError(error);

    });

}
 
    // Reject Advisor
    handleReject(event) {
 
        const recordId = event.currentTarget.dataset.id;
 
        rejectRecord({ recordId })
            .then(() => {
 
                this.showToast(
                    'Success',
                    'Member rejected successfully.',
                    'success'
                );
 
                return refreshApex(this.wiredResult);
 
            })
            .catch(error => {
                this.showError(error);
            });
 
    }
 
    // Generic Success/Warning Toast
    showToast(title, message, variant) {
 
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
 
    // Generic Error Handler
    showError(error) {
 
        console.error('Salesforce Error:', JSON.stringify(error));
 
        let message = 'Unknown Error';
 
        if (error && error.body) {
            if (error.body.message) {
                message = error.body.message;
            } else if (Array.isArray(error.body)) {
                message = error.body.map(e => e.message).join(', ');
            }
        }
 
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: message,
                variant: 'error'
            })
        );
    }
    openRejectModal(event) {

    this.selectedRejectId = event.target.dataset.id;

    this.rejectionReason = '';

    this.showRejectModal = true;

}
closeRejectModal() {

    this.showRejectModal = false;

    this.selectedRejectId = null;

    this.rejectionReason = '';

}
handleReasonChange(event) {

    this.rejectionReason = event.target.value;

}
confirmReject() {

    if (!this.rejectionReason) {

        this.showToast(
            'Error',
            'Please enter rejection reason.',
            'error'
        );

        return;

    }

    rejectRecord({

        recordId: this.selectedRejectId,

        rejectionReason: this.rejectionReason

    })

    .then(() => {

        this.showToast(
            'Success',
            'Applicant Rejected Successfully',
            'success'
        );

        this.closeRejectModal();

        return refreshApex(this.wiredResult);

    })

    .catch(error => {

        this.showError(error);

    });

}

confirmReUpload() {

    if (!this.reUploadReason) {

        this.showToast(
            'Error',
            'Please enter Re-Upload remarks.',
            'error'
        );

        return;
    }

    reuploadRecord({

        recordId: this.selectedReUploadId,
        remarks: this.reUploadReason

    })

    .then((result) => {

        this.showToast(
            'Success',
            result,
            'success'
        );

        this.closeReUploadModal();

        return refreshApex(this.wiredResult);

    })

    .catch(error => {

        this.showError(error);

    });

}
 
}