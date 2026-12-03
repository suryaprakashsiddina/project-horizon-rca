
import { LightningElement, wire } from 'lwc';

import getOpportunities
    from '@salesforce/apex/SUR_CP_SitePlannerController.getOpportunities';

import { updateRecord } from 'lightning/uiRecordApi';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

import ID_FIELD from '@salesforce/schema/Opportunity.Id';
import AMOUNT_FIELD from '@salesforce/schema/Opportunity.Amount';

export default class SurCpSitePlanner extends LightningElement {

    north = 0;
    south = 0;
    west = 0;

    step = '1';
    bandwidth = '100';

    opportunities = [];
    selectedOpportunityId = '';

    isLoading = true;
    isSaving = false;

    error;
    message = '';
    wiredOpportunityResult;

    @wire(getOpportunities)
    wiredOpportunities(result) {

        this.wiredOpportunityResult = result;

        const { data, error } = result;

        if (data) {
            this.opportunities = data;
            this.error = undefined;
            this.isLoading = false;

        } else if (error) {
            this.opportunities = [];
            this.error =
                error.body?.message ||
                error.message ||
                'Unable to load Opportunities';

            this.isLoading = false;
        }
    }

    get opportunityOptions() {
        return this.opportunities.map(opp => ({
            label: opp.Name,
            value: opp.Id
        }));
    }

    get hasNoOpportunities() {
        return this.opportunities.length === 0;
    }

    get selectedOpportunity() {
        return this.opportunities.find(
            opp => opp.Id === this.selectedOpportunityId
        );
    }

    get stepOptions() {
        return [
            { label: '1', value: '1' },
            { label: '5', value: '5' }
        ];
    }

    get bandwidthOptions() {
        return [
            { label: '100 Mbps', value: '100' },
            { label: '500 Mbps', value: '500' },
            { label: '1 Gbps', value: '1000' }
        ];
    }

    get totalSites() {
        return this.north + this.south + this.west;
    }

    get remainingRoom() {
        return Math.max(0, 60 - this.totalSites);
    }

    get capacityPercentage() {
        return (this.totalSites / 60) * 100;
    }

    get adjustedUnitPrice() {

        const adjustments = {
            '100': 0,
            '500': 20,
            '1000': 45
        };

        return 60 + adjustments[this.bandwidth];
    }

    get monthlyEstimate() {

        const sites = this.totalSites;
        const price = this.adjustedUnitPrice;

        const slab1 = Math.min(sites, 10);

        const slab2 = Math.min(
            Math.max(sites - 10, 0),
            15
        );

        const slab3 = Math.max(sites - 25, 0);

        const total =
            slab1 * price +
            slab2 * price * 0.90 +
            slab3 * price * 0.80;

        return Math.round(total * 100) / 100;
    }

    get annualEstimate() {
        return Math.round(
            this.monthlyEstimate * 12 * 100
        ) / 100;
    }

    get disableSave() {
        return (
            this.isLoading ||
            this.isSaving ||
            !!this.error ||
            !this.selectedOpportunity ||
            this.totalSites === 0
        );
    }

    handleOpportunityChange(event) {
        this.selectedOpportunityId = event.detail.value;
        this.message = '';
    }

    handleStepChange(event) {
        this.step = event.detail.value;
    }

    handleBandwidthChange(event) {
        this.bandwidth = event.detail.value;
        this.message = '';
    }

    handleSiteChange(event) {

        const region =
            String(event.detail.region).toLowerCase();

        if (!['north', 'south', 'west'].includes(region)) {
            return;
        }

        const requestedValue = Number(event.detail.value);

        if (!Number.isInteger(requestedValue)) {
            return;
        }

        const otherSites =
            this.totalSites - this[region];

        const maximum = 60 - otherSites;

        this[region] = Math.max(
            0,
            Math.min(requestedValue, maximum)
        );

        this.message = '';
    }

    handleReset() {
        this.north = 0;
        this.south = 0;
        this.west = 0;
        this.step = '1';
        this.bandwidth = '100';
        this.message = '';
    }

    async handleSave() {

        const opportunity = this.selectedOpportunity;

        if (
            !opportunity ||
            !opportunity.Name.startsWith('SUR-CP-')
        ) {
            this.showToast(
                'Access Restricted',
                'Select a SUR-CP Opportunity only.',
                'error'
            );
            return;
        }

        if (this.disableSave) {
            return;
        }

        this.isSaving = true;

        const amount = this.annualEstimate;

        const fields = {};

        fields[ID_FIELD.fieldApiName] = opportunity.Id;
        fields[AMOUNT_FIELD.fieldApiName] = amount;

        try {

            await updateRecord({ fields });

            this.message =
                'Opportunity Amount saved successfully: $' +
                amount.toFixed(2);

            this.showToast(
                'Success',
                this.message,
                'success'
            );

            try {
                await refreshApex(
                    this.wiredOpportunityResult
                );
            } catch (refreshError) {
                this.message +=
                    ' Refresh failed. Reload the page.';
            }

        } catch (error) {

            this.message =
                error.body?.message ||
                error.message ||
                'Unable to update Opportunity';

            this.showToast(
                'Error',
                this.message,
                'error'
            );

        } finally {
            this.isSaving = false;
        }
    }

    showToast(title, message, variant) {

        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}
