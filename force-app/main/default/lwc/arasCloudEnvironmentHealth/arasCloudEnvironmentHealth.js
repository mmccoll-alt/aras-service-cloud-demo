import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getEnvironmentHealth from '@salesforce/apex/ArasCloudEnvironmentHealthController.getEnvironmentHealth';

const ACTIVITY_ALERTS = [
    'CPU utilization spike detected on server NA-PROD-01',
    'Database backup completed successfully',
    'Network latency detected: 340ms average',
    'Auto-scaling triggered: +2 instances added',
    'SSL certificate renewed successfully'
];

const MAINTENANCE_ENTRIES = [
    'Firmware upgrade completed - 2024-03-15',
    'Database migration successful - 2023-11-01',
    'Security patch applied - 2024-01-20'
];

export default class ArasCloudEnvironmentHealth extends NavigationMixin(LightningElement) {
    @api recordId;

    wiredResult;
    payload;
    error;

    activityAlerts = ACTIVITY_ALERTS;
    maintenanceEntries = MAINTENANCE_ENTRIES;

    @wire(getEnvironmentHealth, { caseId: '$recordId' })
    wiredHealth(result) {
        this.wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.payload = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.payload = undefined;
        }
    }

    get isLoading() {
        return this.recordId && this.wiredResult?.loading;
    }

    get hasWireError() {
        return this.error !== undefined;
    }

    get showNoRecordContext() {
        return !this.recordId;
    }

    get showEmptyState() {
        return (
            this.recordId &&
            this.payload &&
            !this.payload.hasCloudEnvironment &&
            !this.isLoading &&
            !this.hasWireError
        );
    }

    get showDashboard() {
        return this.payload?.hasCloudEnvironment === true && !this.isLoading && !this.hasWireError;
    }

    get cloudEnvironment() {
        return this.payload?.cloudEnvironment;
    }

    get displayEnvironmentName() {
        return this.cloudEnvironment?.Environment_Name__c || '—';
    }

    get displayEnvironmentType() {
        return this.formatPicklist(this.cloudEnvironment?.Environment_Type__c);
    }

    get displayRegion() {
        return this.formatPicklist(this.cloudEnvironment?.Region__c);
    }

    get displayStatus() {
        return this.formatPicklist(this.cloudEnvironment?.Status__c);
    }

    get statusBadgeClass() {
        const s = this.cloudEnvironment?.Status__c;
        const base = 'slds-badge';
        if (s === 'Active') {
            return `${base} slds-theme_success`;
        }
        if (s === 'Under_Maintenance') {
            return `${base} slds-theme_warning`;
        }
        if (s === 'Offline') {
            return `${base} slds-theme_error`;
        }
        return base;
    }

    get heartbeatValue() {
        return this.cloudEnvironment?.Last_Heartbeat_Date__c;
    }

    get maintenanceWindowValue() {
        return this.cloudEnvironment?.Next_Maintenance_Window__c;
    }

    formatPicklist(value) {
        if (!value) {
            return '—';
        }
        return value.replace(/_/g, ' ');
    }

    handleViewDetails() {
        const id = this.cloudEnvironment?.Id;
        if (!id) {
            return;
        }
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: id,
                objectApiName: 'Cloud_Environment__c',
                actionName: 'view'
            }
        });
    }

    get viewDetailsDisabled() {
        return !this.cloudEnvironment?.Id;
    }
}
