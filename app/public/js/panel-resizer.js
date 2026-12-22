/**
 * Panel Resizer - Handles resizing of panels by dragging
 */
class PanelResizer {
    constructor(options) {
        this.divider = document.getElementById(options.dividerId);
        this.leftPanel = document.getElementById(options.leftPanelId);
        this.rightPanel = document.getElementById(options.rightPanelId);
        this.container = document.getElementById(options.containerId) || this.leftPanel.parentElement;
        this.minLeftWidth = options.minLeftWidth || 200;
        this.minRightWidth = options.minRightWidth || 200;
        
        this.isDragging = false;
        this.startX = 0;
        this.startLeftWidth = 0;
        
        // Store initial panel width in local storage if it exists
        this.storageKey = options.storageKey || 'panelWidth';
        
        // Add debug option
        this.debug = options.debug || false;
        
        this.init();
    }
    
    init() {
        if (this.debug) console.log('Initializing panel resizer');
        
        // Try to restore previous panel width from localStorage
        const savedWidth = localStorage.getItem(this.storageKey);
        const defaultWidth = this.container.clientWidth * 0.45;
        const requestedWidth = savedWidth
            ? (savedWidth.trim().endsWith('%')
                ? this.container.clientWidth * parseFloat(savedWidth) / 100
                : parseFloat(savedWidth))
            : defaultWidth;
        this.leftPanel.style.width = this.clampWidth(requestedWidth) + 'px';
        if (this.debug && savedWidth) console.log('Restored width from localStorage:', this.leftPanel.style.width);
        
        this.divider.addEventListener('pointerdown', this.startDrag.bind(this));
        this.divider.addEventListener('pointermove', this.drag.bind(this));
        this.divider.addEventListener('lostpointercapture', this.stopDrag.bind(this));
        window.addEventListener('blur', this.stopDrag.bind(this));

        // Double click to reset
        this.divider.addEventListener('dblclick', this.resetPanels.bind(this));
    }
    
    startDrag(e) {
        if (!e.isPrimary || e.button !== 0 || this.isDragging) return;

        // Keep receiving moves and release even over the Linux iframe.
        this.divider.setPointerCapture(e.pointerId);
        this.pointerId = e.pointerId;
        this.isDragging = true;
        this.divider.classList.add('dragging');
        this.startX = e.clientX;
        this.startLeftWidth = this.leftPanel.offsetWidth;
        document.body.classList.add('no-select');
        e.preventDefault();
    }

    drag(e) {
        if (!this.isDragging || e.pointerId !== this.pointerId) return;

        const width = this.startLeftWidth + e.clientX - this.startX;
        this.leftPanel.style.width = this.clampWidth(width) + 'px';
    }

    clampWidth(width) {
        const maxWidth = Math.min(
            this.container.clientWidth * 0.7,
            this.container.clientWidth - this.divider.offsetWidth - this.minRightWidth
        );
        return Math.max(this.minLeftWidth, Math.min(Number.isFinite(width) ? width : this.container.clientWidth * 0.45, maxWidth));
    }

    stopDrag() {
        if (!this.isDragging) return;
        
        this.isDragging = false;
        this.divider.classList.remove('dragging');
        document.body.classList.remove('no-select');
        
        // Save the actual width after CSS constraints have been applied.
        this.leftPanel.style.width = this.leftPanel.offsetWidth + 'px';
        localStorage.setItem(this.storageKey, this.leftPanel.style.width);
        
        if (this.debug) {
            console.log('Drag stopped. New width:', this.leftPanel.style.width);
        }
    }
    
    resetPanels() {
        // Reset to the roomier default width (45%).
        this.leftPanel.style.width = this.clampWidth(this.container.clientWidth * 0.45) + 'px';
        localStorage.setItem(this.storageKey, this.leftPanel.style.width);
        
        if (this.debug) {
            console.log('Panels reset to default width');
        }
    }
}

// Initialize the panel resizer when the DOM is loaded
document.addEventListener('DOMContentLoaded', function() {
    // Create a global instance of PanelResizer
    window.panelResizer = new PanelResizer({
        dividerId: 'panelDivider',
        leftPanelId: 'questionPanel',
        rightPanelId: 'vncPanel',
        containerId: 'mainContainer',
        minLeftWidth: 280, // Keep long task descriptions readable
        minRightWidth: 300, // Minimum width for VNC panel
        storageKey: 'examPanelWidth',
    });
}); 
