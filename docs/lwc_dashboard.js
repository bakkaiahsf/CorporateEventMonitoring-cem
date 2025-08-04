// cemDashboard.js
import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getMonitoringOverview from '@salesforce/apex/CEMController.getMonitoringOverview';
import triggerManualRefresh from '@salesforce/apex/CEMController.triggerManualRefresh';
import getAPIHealthStatus from '@salesforce/apex/CEMController.getAPIHealthStatus';

export default class CemDashboard extends LightningElement {
    @api recordId; // Account ID
    @track overviewData;
    @track apiHealthData;
    @track isLoading = true;
    @track isRefreshing = false;
    @track error;

    // Wire methods for data loading
    @wire(getMonitoringOverview, { accountId: '$recordId' })
    wiredOverview(result) {
        this.overviewWireResult = result;
        if (result.data) {
            this.overviewData = result.data;
            this.error = undefined;
        } else if (result.error) {
            this.error = result.error;
            this.overviewData = undefined;
        }
        this.isLoading = false;
    }

    @wire(getAPIHealthStatus)
    wiredAPIHealth(result) {
        this.apiHealthWireResult = result;
        if (result.data) {
            this.apiHealthData = result.data;
        } else if (result.error) {
            console.error('API Health Error:', result.error);
        }
    }

    // Computed properties for UI display
    get hasMonitoringData() {
        return this.overviewData && this.overviewData.account;
    }

    get isMonitoringActive() {
        return this.overviewData?.monitoringSetting?.Monitor_Active__c === true;
    }

    get riskScoreClass() {
        if (!this.overviewData?.account?.CEM_Risk_Score__c) return 'risk-unknown';
        
        const score = this.overviewData.account.CEM_Risk_Score__c;
        if (score >= 0.8) return 'risk-high';
        if (score >= 0.5) return 'risk-medium';
        return 'risk-low';
    }

    get riskScorePercentage() {
        if (!this.overviewData?.account?.CEM_Risk_Score__c) return 0;
        return Math.round(this.overviewData.account.CEM_Risk_Score__c * 100);
    }

    get formattedRiskScore() {
        return this.riskScorePercentage + '%';
    }

    get hasRecentEvents() {
        return this.overviewData?.recentEvents?.length > 0;
    }

    get recentEventsSummary() {
        if (!this.hasRecentEvents) return 'No recent events';
        
        const count = this.overviewData.recentEvents.length;
        return `${count} event${count > 1 ? 's' : ''} in the last 30 days`;
    }

    get lastEventDate() {
        if (!this.overviewData?.account?.CEM_Last_Event_Date__c) return 'Never';
        
        const eventDate = new Date(this.overviewData.account.CEM_Last_Event_Date__c);
        return eventDate.toLocaleDateString();
    }

    get monitoringStatus() {
        if (!this.overviewData?.monitoringSetting) return 'Not Configured';
        return this.isMonitoringActive ? 'Active' : 'Inactive';
    }

    get monitoringStatusClass() {
        if (!this.overviewData?.monitoringSetting) return 'status-warning';
        return this.isMonitoringActive ? 'status-success' : 'status-error';
    }

    get highPriorityEventCount() {
        return this.overviewData?.highPriorityEvents || 0;
    }

    get hasHighPriorityEvents() {
        return this.highPriorityEventCount > 0;
    }

    get apiHealthSummary() {
        if (!this.apiHealthData) return 'Checking...';
        
        const statuses = [
            this.apiHealthData.companiesHouseStatus,
            this.apiHealthData.gazetteStatus,
            this.apiHealthData.einsteinStatus
        ];
        
        const healthyCount = statuses.filter(status => status === 'Healthy').length;
        return `${healthyCount}/${statuses.length} APIs Healthy`;
    }

    get apiHealthClass() {
        if (!this.apiHealthData) return 'api-unknown';
        
        const statuses = [
            this.apiHealthData.companiesHouseStatus,
            this.apiHealthData.gazetteStatus,
            this.apiHealthData.einsteinStatus
        ];
        
        const healthyCount = statuses.filter(status => status === 'Healthy').length;
        if (healthyCount === statuses.length) return 'api-healthy';
        if (healthyCount > 0) return 'api-warning';
        return 'api-error';
    }

    // Event handlers
    handleRefresh() {
        this.isRefreshing = true;
        
        triggerManualRefresh({ accountId: this.recordId })
            .then(result => {
                this.showToast('Success', result, 'success');
                // Refresh the data after manual refresh
                return Promise.all([
                    refreshApex(this.overviewWireResult),
                    refreshApex(this.apiHealthWireResult)
                ]);
            })
            .catch(error => {
                this.showToast('Error', error.body?.message || 'Failed to refresh data', 'error');
            })
            .finally(() => {
                this.isRefreshing = false;
            });
    }

    handleConfigureMonitoring() {
        // Navigate to configuration panel or open modal
        this.template.querySelector('c-cem-configuration-panel')?.show();
    }

    handleViewAllEvents() {
        // Navigate to events list view
        this.dispatchEvent(new CustomEvent('viewallevents', {
            detail: { accountId: this.recordId }
        }));
    }

    handleEventAction(event) {
        const { eventId, action } = event.detail;
        
        // Handle event actions (acknowledge, dismiss, etc.)
        this.dispatchEvent(new CustomEvent('eventaction', {
            detail: { eventId, action }
        }));
    }

    // Utility methods
    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }

    // Lifecycle methods
    connectedCallback() {
        // Set up periodic refresh for API health (every 5 minutes)
        if (!this.refreshInterval) {
            this.refreshInterval = setInterval(() => {
                refreshApex(this.apiHealthWireResult);
            }, 300000); // 5 minutes
        }
    }

    disconnectedCallback() {
        // Clean up interval
        if (this.refreshInterval) {
            clearInterval(this.refreshInterval);
            this.refreshInterval = null;
        }
    }

    // Public methods for parent components
    @api
    refreshData() {
        this.isLoading = true;
        return Promise.all([
            refreshApex(this.overviewWireResult),
            refreshApex(this.apiHealthWireResult)
        ]).finally(() => {
            this.isLoading = false;
        });
    }

    @api
    getMonitoringStatus() {
        return {
            isActive: this.isMonitoringActive,
            hasEvents: this.hasRecentEvents,
            riskScore: this.riskScorePercentage,
            apiHealth: this.apiHealthSummary
        };
    }
}