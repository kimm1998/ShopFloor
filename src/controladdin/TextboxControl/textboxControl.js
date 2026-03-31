document.addEventListener("DOMContentLoaded", () => {
    // --- Global Variables ---
    const container = document.getElementById('controlAddIn');
    const inputId = 'barcodeInput';

    // Initialize
    initializeEventListeners();

    // Try to set initial focus when the add-in loads and notify AL that we're initialized
    setTimeout(() => {
        const input = document.getElementById(inputId);
        if (input) {
            try {
                input.focus();
            } catch (e) {
                // ignore
            }
        }
        // Fire the AL event declared in the control add-in
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod('OnInitialized', []);
    }, 50);

    // --- Helper Functions ---
    function invokeOnFocusOut(barcode) {
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod('OnFocusOut', [barcode]);
    }

    // --- Event Handlers ---

    function onFocusOutHandler(event) {
        if (event.target && event.target.id === inputId) {
            const barcode = event.target.value?.trim();
            if (barcode) {
                invokeOnFocusOut(barcode);
                refocusInput();
            }
        }
    }

    function onKeyDownHandler(event) {
        if (event.target.id === inputId && event.key === 'Enter') {
            event.preventDefault();  // Prevent form submit or default behavior
            event.target.blur();     // Trigger focusout event
        }
    }

    // --- Initialization ---

    function initializeEventListeners() {
        if (!container) return;
        container.addEventListener('focusout', onFocusOutHandler);
        container.addEventListener('keydown', onKeyDownHandler);
    }

    function SetFocusOnField(fieldNo) {
        const el = window.parent.document.querySelector(`[controlname^='${fieldNo}'] input`);
        if (el) el.focus();
    }

});

// --- Global Functions ---

function refocusInput() {
    clearInput();
    setTimeout(() => {
        const input = document.getElementById('barcodeInput');
        if (input) input.focus();
    }, 100); // Delay gives browser time to complete blur/focusout handling
}

function GetValue() {
    const input = document.getElementById('barcodeInput');
    return input ? input.value : '';
}

function clearInput() {
    const input = document.getElementById('barcodeInput');
    if (input) input.value = "";
}
