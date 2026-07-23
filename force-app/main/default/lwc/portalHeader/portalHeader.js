import { LightningElement, wire } from 'lwc';
import getLoggedInUser from '@salesforce/apex/PortalHeaderController.getLoggedInUser';

export default class PortalHeader extends LightningElement {

    logo = 'https://ajsd4--dev.sandbox.my.site.com/cdn-cgi/image/format=auto,onerror=redirect/famsportal/sfsites/c/cms/delivery/media/MCQKI2YGD3CBHCVCEEMSAI3LCYWA?version=1.1&channelId=0aph200000002eX';

    userName;
    showMenu = false;

   @wire(getLoggedInUser)
wiredUser({ data, error }) {

    console.log('DATA:', data);
    console.log('ERROR:', error);

    if (data) {
        this.userName = data;
    } else if (error) {
        console.error(error);
    }
}
    connectedCallback() {

    document.addEventListener('click', this.closeMenu);

}

disconnectedCallback() {

    document.removeEventListener('click', this.closeMenu);

}

closeMenu = () => {

    this.showMenu = false;

}

    toggleMenu(event) {

    event.stopPropagation();

    this.showMenu = !this.showMenu;

}

    logout() {
    if (confirm('Are you sure you want to logout?')) {
        window.location.replace('/secur/logout.jsp?retUrl=/famsportal');
    }
}
}