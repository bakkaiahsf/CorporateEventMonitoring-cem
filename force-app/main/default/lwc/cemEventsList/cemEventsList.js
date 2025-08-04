import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getCorporateEvents from '@salesforce/apex/CEMController.getCorporateEvents';

const COLUMNS = [
    {
        label: 'Event Type',
        fieldName: 'Event_Type__c',
        type: 'text',
        sortable: true
    },
    {
        label: 'Event Date',
        fieldName: 'Event_Date__c',
        type: 'date',
        sortable: true
    },
    {
        label: 'Impact Level',
        fieldName: 'Impact_Level__c',
        type: 'text',
        cellAttributes: {
            class: { fieldName: 'impactClass' }
        }
    },
    {
        label: 'Created Date',
        fieldName: 'CreatedDate',
        type: 'date',
        sortable: true
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View Details', name: 'view_details' },
                { label: 'Acknowledge', name: 'acknowledge' },
                { label: 'Dismiss', name: 'dismiss' }
            ]
        }
    }
];

export default class CemEventsList extends LightningElement {
    @api recordId;
    @track events = [];
    @track isLoading = false;
    @track selectedEventType = '';
    @track selectedImpactLevel = '';
    @track searchTerm = '';
    
    // Pagination
    @track currentPage = 1;
    @track pageSize = 25;
    @track totalRecords = 0;
    @track hasMore = false;

    columns = COLUMNS;

    get eventTypeOptions() {
        return [
            { label: 'All Types', value: '' },
            { label: 'Director Appointment', value: 'Director Appointment' },
            { label: 'Director Resignation', value: 'Director Resignation' },
            { label: 'Address Change', value: 'Address Change' },
            { label: 'Name Change', value: 'Name Change' },
            { label: 'Status Change', value: 'Status Change' },
            { label: 'Insolvency', value: 'Insolvency' },
            { label: 'Liquidation', value: 'Liquidation' },
            { label: 'Administration', value: 'Administration' }
        ];
    }

    get impactLevelOptions() {
        return [
            { label: 'All Levels', value: '' },
            { label: 'High', value: 'High' },
            { label: 'Medium', value: 'Medium' },
            { label: 'Low', value: 'Low' }
        ];
    }

    get showPagination() {
        return this.totalRecords > this.pageSize;
    }

    get startRecord() {
        return ((this.currentPage - 1) * this.pageSize) + 1;
    }

    get endRecord() {
        return Math.min(this.currentPage * this.pageSize, this.totalRecords);
    }

    get isFirstPage() {
        return this.currentPage <= 1;
    }

    get isLastPage() {
        return !this.hasMore;
    }

    connectedCallback() {
        this.loadEvents();
    }

    async loadEvents() {
        if (!this.recordId) return;

        this.isLoading = true;
        try {
            const offset = (this.currentPage - 1) * this.pageSize;
            const result = await getCorporateEvents({
                accountId: this.recordId,
                eventType: this.selectedEventType,
                impactLevel: this.selectedImpactLevel,
                limitSize: this.pageSize,
                offset: offset
            });

            this.events = result.events.map(event => ({
                ...event,
                impactClass: this.getImpactClass(event.Impact_Level__c)
            }));
            
            this.totalRecords = result.totalCount;
            this.hasMore = result.hasMore;

        } catch (error) {
            this.showToast('Error', 'Failed to load events', 'error');
            console.error('Error loading events:', error);
        } finally {
            this.isLoading = false;
        }
    }

    getImpactClass(impactLevel) {
        switch (impactLevel) {
            case 'High':
                return 'slds-text-color_error';
            case 'Medium':
                return 'slds-text-color_warning';
            case 'Low':
                return 'slds-text-color_success';
            default:
                return '';
        }
    }

    handleEventTypeChange(event) {
        this.selectedEventType = event.detail.value;
        this.currentPage = 1;
        this.loadEvents();
    }

    handleImpactLevelChange(event) {
        this.selectedImpactLevel = event.detail.value;
        this.currentPage = 1;
        this.loadEvents();
    }

    handleSearchChange(event) {
        this.searchTerm = event.target.value;
        // Implement search functionality
        this.currentPage = 1;
        this.loadEvents();
    }

    handleRefresh() {
        this.loadEvents();
    }

    handleExport() {
        this.showToast('Info', 'Export functionality coming soon', 'info');
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.loadEvents();
        }
    }

    handleNext() {
        if (this.hasMore) {
            this.currentPage++;
            this.loadEvents();
        }
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        
        switch (actionName) {
            case 'view_details':
                this.viewEventDetails(row);
                break;
            case 'acknowledge':
                this.acknowledgeEvent(row);
                break;
            case 'dismiss':
                this.dismissEvent(row);
                break;
        }
    }

    viewEventDetails(event) {
        // Navigate to event detail page
        this.showToast('Info', `Viewing details for ${event.Event_Type__c}`, 'info');
    }

    acknowledgeEvent(event) {
        this.showToast('Success', `Event acknowledged: ${event.Event_Type__c}`, 'success');
        this.loadEvents();
    }

    dismissEvent(event) {
        this.showToast('Success', `Event dismissed: ${event.Event_Type__c}`, 'success');
        this.loadEvents();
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