//(function () {
//  if (window._dgBatchDownloaderInitialized) return;
//  window._dgBatchDownloaderInitialized = true;
//
//  function emitProgress(index, status, progress) {
//    window.dispatchEvent(
//      new CustomEvent("dg-download-progress", {
//        detail: JSON.stringify({ index, status, progress }),
//      })
//    );
//  }
//
//  async function downloadSingleFile(item, index, dirHandle) {
//    emitProgress(index, "downloading", 0);
//
//    try {
//      // Same-origin proxy se fetch karo (0% CORS block + exact Content-Length)
//      const proxyUrl = `/api/download-proxy?url=${encodeURIComponent(item.url)}`;
//      const response = await fetch(proxyUrl);
//      if (!response.ok) throw new Error(`HTTP ${response.status}`);
//
//      const contentLength = Number(response.headers.get("content-length") || 0);
//      const reader = response.body.getReader();
//      const chunks = [];
//      let received = 0;
//
//      while (true) {
//        const { done, value } = await reader.read();
//        if (done) break;
//        chunks.push(value);
//        received += value.length;
//
//        if (contentLength > 0) {
//          const pct = Math.min(99, Math.round((received / contentLength) * 100));
//          emitProgress(index, "downloading", pct);
//        }
//      }
//
//      const blob = new Blob(chunks, { type: "video/mp4" });
//
//      if (dirHandle) {
//        // Selected folder ke andar exact file create & write karo
//        const fileHandle = await dirHandle.getFileHandle(item.fileName, {
//          create: true,
//        });
//        const writable = await fileHandle.createWritable();
//        await writable.write(blob);
//        await writable.close();
//      } else {
//        const blobUrl = URL.createObjectURL(blob);
//        const link = document.createElement("a");
//        link.href = blobUrl;
//        link.download = item.fileName;
//        link.style.display = "none";
//        document.body.appendChild(link);
//        link.click();
//        link.remove();
//        setTimeout(() => URL.revokeObjectURL(blobUrl), 5000);
//      }
//
//      emitProgress(index, "done", 100);
//    } catch (err) {
//      console.error("Video download failed:", item.fileName, err);
//      emitProgress(index, "error", 0);
//    }
//  }
//
//  async function startBatchDownload(tasksJson) {
//    let tasks = [];
//    try {
//      tasks = JSON.parse(tasksJson);
//    } catch (_) {
//      window.dispatchEvent(new CustomEvent("dg-download-finished"));
//      return;
//    }
//
//    let dirHandle = null;
//    if ("showDirectoryPicker" in window) {
//      try {
//        dirHandle = await window.showDirectoryPicker({ mode: "readwrite" });
//      } catch (_) {
//        window.dispatchEvent(new CustomEvent("dg-download-cancelled"));
//        return;
//      }
//    }
//
//    for (let i = 0; i < tasks.length; i++) {
//      await downloadSingleFile(tasks[i], i, dirHandle);
//      await new Promise((resolve) => setTimeout(resolve, 200));
//    }
//
//    window.dispatchEvent(new CustomEvent("dg-download-finished"));
//  }
//
//  window.addEventListener("dg-start-batch", function (event) {
//    startBatchDownload(event.detail);
//  });
//})();


(function () {
  if (window._dgBatchDownloaderInitialized) return;
  window._dgBatchDownloaderInitialized = true;

  const _downloadedBlobCache = new Map();
  let isBatchRunning = false;

  function emitProgress(index, status, progress) {
    window.dispatchEvent(
      new CustomEvent("dg-download-progress", {
        detail: JSON.stringify({ index, status, progress }),
      })
    );
  }

  async function saveBlobToDisk(blob, fileName, dirHandle) {
    if (dirHandle) {
      const fileHandle = await dirHandle.getFileHandle(fileName, {
        create: true,
      });
      const writable = await fileHandle.createWritable();
      await writable.write(blob);
      await writable.close();
    } else {
      const blobUrl = URL.createObjectURL(blob);
      const link = document.createElement("a");
      link.href = blobUrl;
      link.download = fileName;
      link.style.display = "none";
      document.body.appendChild(link);
      link.click();
      link.remove();
      setTimeout(() => URL.revokeObjectURL(blobUrl), 10000);
    }
  }

  async function downloadSingleFile(item, index, dirHandle) {
    emitProgress(index, "downloading", 5);

    try {
      // 1. Agar pehle se downloaded hai toh bina URL hit kiye seedha save karo
      if (_downloadedBlobCache.has(item.url)) {
        const cachedBlob = _downloadedBlobCache.get(item.url);
        await saveBlobToDisk(cachedBlob, item.fileName, dirHandle);
        emitProgress(index, "done", 100);
        return;
      }

      const isLocal =
              window.location.hostname === "localhost" ||
              window.location.hostname === "127.0.0.1";
            const proxyUrl = isLocal
              ? `http://${window.location.hostname}:8084/api/download-proxy?url=${encodeURIComponent(item.url)}`
              : `/api/download-proxy?url=${encodeURIComponent(item.url)}`;

      let response = null;
      try {
        const proxyRes = await fetch(proxyUrl);
        if (proxyRes.ok) {
          response = proxyRes;
        }
      } catch (_) {}

      if (!response) {
        response = await fetch(item.url);
      }

      if (!response.ok) throw new Error(`HTTP ${response.status}`);

      // HTML/JSON/XML error page ko .mp4 save hone se roko
      const contentType = (response.headers.get("content-type") || "").toLowerCase();
      if (
        contentType.includes("text/html") ||
        contentType.includes("application/json") ||
        contentType.includes("application/xml")
      ) {
        throw new Error(`Invalid video content-type: ${contentType}`);
      }

      const contentLength = Number(response.headers.get("content-length") || 0);
      const reader = response.body.getReader();
      const chunks = [];
      let received = 0;

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        chunks.push(value);
        received += value.length;

        if (contentLength > 0) {
          const pct = Math.min(99, Math.max(10, Math.round((received / contentLength) * 100)));
          emitProgress(index, "downloading", pct);
        } else {
          emitProgress(index, "downloading", 55);
        }
      }

      const blob = new Blob(chunks, { type: "video/mp4" });
      if (blob.size < 4096) {
        throw new Error("Downloaded file is empty or corrupt");
      }

      _downloadedBlobCache.set(item.url, blob);
      await saveBlobToDisk(blob, item.fileName, dirHandle);
      emitProgress(index, "done", 100);
    } catch (err) {
      console.error("Video download failed:", item.fileName, err);
      emitProgress(index, "error", 0);
    }
  }

  async function startBatchDownload(tasksJson) {
    if (isBatchRunning) return;
    isBatchRunning = true;

    let tasks = [];
    try {
      tasks = JSON.parse(tasksJson);
    } catch (_) {
      isBatchRunning = false;
      window.dispatchEvent(new CustomEvent("dg-download-finished"));
      return;
    }

    let dirHandle = null;
    if ("showDirectoryPicker" in window) {
      try {
        dirHandle = await window.showDirectoryPicker({ mode: "readwrite" });
      } catch (_) {
        isBatchRunning = false;
        window.dispatchEvent(new CustomEvent("dg-download-cancelled"));
        return;
      }
    }

    try {
      for (let i = 0; i < tasks.length; i++) {
        await downloadSingleFile(tasks[i], i, dirHandle);
        await new Promise((resolve) => setTimeout(resolve, 200));
      }
    } finally {
      isBatchRunning = false;
      window.dispatchEvent(new CustomEvent("dg-download-finished"));
    }
  }

  window.addEventListener("dg-start-batch", function (event) {
    startBatchDownload(event.detail);
  });
})();