(function () {
    setInterval(function () {
        Microsoft.Dynamics.NAV.InvokeExtensibilityMethod('OnPing', []);
    }, 5000); // every 5 seconds
})();
