  var container = document.getElementById('controlAddIn');

    container.innerHTML = `
       <div class="barcode-container">
            <label class="barcode-label">Barcode</label>
            <input type="text" id="barcodeInput" class="barcode-input" autofocus placeholder="Scan Barcode..." />
        </div>
    `;