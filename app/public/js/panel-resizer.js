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
        if (savedWidth) {
            this.leftPanel.style.width = savedWidth;
            if (this.debug) console.log('Restored width from localStorage:', savedWidth);
        }
        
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

        const maxWidth = this.container.clientWidth - this.divider.offsetWidth - this.minRightWidth;
        const width = this.startLeftWidth + e.clientX - this.startX;
        this.leftPanel.style.width = Math.max(this.minLeftWidth, Math.min(width, maxWidth)) + 'px';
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
        // Reset to default width (30%)
        this.leftPanel.style.width = '30%';
        localStorage.setItem(this.storageKey, '30%');
        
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
        minLeftWidth: 200, // Minimum width for question panel
        minRightWidth: 300, // Minimum width for VNC panel
        storageKey: 'examPanelWidth',
    });
}); 