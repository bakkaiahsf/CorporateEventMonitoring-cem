import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import getMonitoringOverview from '@salesforce/apex/CEMController.getMonitoringOverview';
import updateMonitoringSettings from '@salesforce/apex/CEMController.updateMonitoringSettings';

export default class CemDashboard extends LightningElement {
    @api recordId;
    @track isLoading = false;
    @track overviewData = {};
    @track isMonitorActive = false;
    @track monitoringFrequency = 'Daily';
    @track companyNumber = '';

    wiredOverviewResult;

    get totalEvents() {
        return this.overviewData.totalEvents || 0;
    }

    get highPriorityEvents() {
        return this.overviewData.highPriorityEvents || 0;
    }

    get monitoringStatus() {
        return this.overviewData.account?.CEM_Monitor_Status__c || 'Inactive';
    }

    get lastCheckDate() {
        if (this.overviewData.monitoringSetting?.Last_Check_Date__c) {
            return new Date(this.overviewData.monitoringSetting.Last_Check_Date__c).toLocaleDateString();
        }
        return 'Never';
    }

    get recentEvents() {
        if (this.overviewData.recentEvents) {
            return this.overviewData.recentEvents.map(event => ({
                ...event,
                impactClass: this.getImpactClass(event.Impact_Level__c)
            }));
        }
        return null;
    }

    get frequencyOptions() {
        return [
            { label: 'Real-time', value: 'Real-time' },
            { label: 'Hourly', value: 'Hourly' },
            { label: 'Daily', value: 'Daily' },
            { label: 'Weekly', value: 'Weekly' }
        ];
    }

    @wire(getMonitoringOverview, { accountId: '$recordId' })
    wiredOverview(result) {
        this.wiredOverviewResult = result;
        if (result.data) {
            this.overviewData = result.data;
            this.updateFormFields();
        } else if (result.error) {
            this.showToast('Error', 'Failed to load monitoring overview', 'error');
        }
    }

    updateFormFields() {
        if (this.overviewData.monitoringSetting) {
            const setting = this.overviewData.monitoringSetting;
            this.isMonitorActive = setting.Monitor_Active__c || false;
            this.monitoringFrequency = setting.Monitoring_Frequency__c || 'Daily';
            this.companyNumber = setting.External_Company_ID__c || '';
        }
        if (this.overviewData.account) {
            this.companyNumber = this.companyNumber || this.overviewData.account.Companies_House_Number__c || '';
        }
    }

    getImpactClass(impactLevel) {
        switch (impactLevel) {
            case 'High':
                return 'impact-high';
            case 'Medium':
                return 'impact-medium';
            case 'Low':
                return 'impact-low';
            default:
                return '';
        }
    }

    handleMonitorToggle(event) {
        this.isMonitorActive = event.detail.checked;
    }

    handleFrequencyChange(event) {
        this.monitoringFrequency = event.detail.value;
    }

    handleCompanyNumberChange(event) {
        this.companyNumber = event.target.value;
    }

    async handleSaveSettings() {
        this.isLoading = true;
        try {
            const settingsData = {
                monitorActive: this.isMonitorActive,
                monitoringFrequency: this.monitoringFrequency,
                companyNumber: this.companyNumber
            };

            await updateMonitoringSettings({
                accountId: this.recordId,
                settingsData: JSON.stringify(settingsData)
            });

            this.showToast('Success', 'Monitoring settings updated successfully', 'success');
            
            // Refresh the overview data
            return refreshApex(this.wiredOverviewResult);
            
        } catch (error) {
            this.showToast('Error', error.body?.message || 'Failed to update settings', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    handleTestConnection() {
        this.showToast('Info', 'Connection test initiated', 'info');
        // TODO: Implement connection test
    }

    async handleRefresh() {
        this.isLoading = true;
        try {
            await refreshApex(this.wiredOverviewResult);
        } catch (error) {
            this.showToast('Error', 'Failed to refresh data', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        });
        this.dispatchEvent(evt);
    }
}