
import { LightningElement, api } from 'lwc';

export default class SurCpSiteCounter extends LightningElement {

    @api label;
    @api value = 0;
    @api step = 1;
    @api remainingRoom = 60;

    get disableDecrease() {
        return Number(this.value) === 0;
    }

    get disableIncrease() {
        return Number(this.remainingRoom) === 0;
    }

    handleIncrease() {
        const increment = Math.min(
            Number(this.step),
            Number(this.remainingRoom)
        );

        this.notifyParent(
            Number(this.value) + increment
        );
    }

    handleDecrease() {
        this.notifyParent(
            Math.max(
                0,
                Number(this.value) - Number(this.step)
            )
        );
    }

    notifyParent(newValue) {
        this.dispatchEvent(
            new CustomEvent('sitechange', {
                detail: {
                    region: this.label,
                    value: newValue
                }
            })
        );
    }
}
