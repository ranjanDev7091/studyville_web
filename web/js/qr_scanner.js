(function () {
  if (window._dgQrScannerInitialized) return;
  window._dgQrScannerInitialized = true;

  let html5QrInstance = null;
  let isScanning = false;

  const QR_SCRIPT_SOURCES = [
    "/js/html5-qrcode.min.js",
    "https://unpkg.com/html5-qrcode@2.3.8/html5-qrcode.min.js",
    "https://cdn.jsdelivr.net/npm/html5-qrcode@2.3.8/html5-qrcode.min.js",
  ];

  function loadScriptFromUrl(url) {
    return new Promise((resolve, reject) => {
      const old = document.getElementById("dg-html5-qrcode-script");
      if (old) old.remove();

      const script = document.createElement("script");
      script.id = "dg-html5-qrcode-script";
      script.src = url;
      script.async = true;
      script.onload = () => {
        if (window.Html5Qrcode) resolve();
        else reject(new Error("Html5Qrcode missing after load"));
      };
      script.onerror = () => reject(new Error("Failed: " + url));
      document.head.appendChild(script);
    });
  }

  async function loadQrLib() {
    if (window.Html5Qrcode) return;
    for (const src of QR_SCRIPT_SOURCES) {
      try {
        await loadScriptFromUrl(src);
        if (window.Html5Qrcode) return;
      } catch (_) {}
    }
    throw new Error("Could not load QR scanner library.");
  }

  function emitQrStatus(status, message) {
    window.dispatchEvent(
      new CustomEvent("dg-qr-status", {
        detail: JSON.stringify({ status, message }),
      })
    );
  }

  async function stopCameraScanner() {
    if (html5QrInstance) {
      try {
        if (isScanning) await html5QrInstance.stop();
        html5QrInstance.clear();
      } catch (_) {}
    }
    html5QrInstance = null;
    isScanning = false;
  }

  async function startCameraScanner(elementId) {
    await stopCameraScanner();
    emitQrStatus("starting", "Requesting camera access...");

    try {
      await loadQrLib();
      const container = document.getElementById(elementId);
      if (!container) return;

      html5QrInstance = new window.Html5Qrcode(elementId);

      const config = {
        fps: 15,
        qrbox: { width: 220, height: 220 },
      };

      const onSuccess = async (decodedText) => {
        if (!isScanning) return;
        await stopCameraScanner();
        window.dispatchEvent(
          new CustomEvent("dg-qr-scanned", {
            detail: decodedText,
          })
        );
      };

      try {
        await html5QrInstance.start(
          { facingMode: "environment" },
          config,
          onSuccess,
          () => {}
        );
      } catch (_) {
        const cameras = await window.Html5Qrcode.getCameras();
        if (!cameras || cameras.length === 0) {
          throw new Error("No camera found on this device.");
        }
        await html5QrInstance.start(
          cameras[0].id,
          config,
          onSuccess,
          () => {}
        );
      }

      isScanning = true;
      emitQrStatus("scanning", "Scanning for magic...");
    } catch (err) {
      isScanning = false;
      const msg =
        err && err.message
          ? err.message
          : "Camera permission denied or camera not available.";
      emitQrStatus("error", msg);
    }
  }

  window.addEventListener("dg-qr-start", function (event) {
    const targetId = event.detail || "dg-qr-reader-box";
    startCameraScanner(targetId);
  });

  window.addEventListener("dg-qr-stop", function () {
    stopCameraScanner();
  });
})();