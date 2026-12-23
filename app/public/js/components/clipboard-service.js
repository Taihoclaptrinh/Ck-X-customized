/**
 * Clipboard Service
 * Handles clipboard-related functionality
 */

/**
 * Copy text to remote desktop clipboard via facilitator API
 * @param {string} content - Text content to copy
 * @private
 */
async function copyToRemoteClipboard(content) {
    try {
        // Fire and forget API call
        fetch('/facilitator/api/v1/remote-desktop/clipboard', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ content })
        });
    } catch (error) {
        console.error('Failed to copy to remote clipboard:', error);
        // Don't throw error as this is a non-critical operation
    }
}

/**
 * Setup click-to-copy functionality for inline code elements
 * Uses event delegation to handle all inline-code elements
 */
function setupInlineCodeCopy() {
    document.addEventListener('click', function(event) {
        if (event.target && event.target.matches('.inline-code')) {
            const codeText = event.target.textContent;

            // Copy to remote desktop clipboard
            copyToRemoteClipboard(codeText);
            
            // Copy to local clipboard
            navigator.clipboard.writeText(codeText).catch(err => {
                console.error('Could not copy text to clipboard:', err);
            });

        }
    });
}

export function setupCopyButton(button, getText, emptyHint) {
    const label = button.textContent;
    let reset;
    button.addEventListener('mousedown', event => event.preventDefault());
    button.addEventListener('click', async () => {
        const text = getText();
        if (!text) {
            button.textContent = emptyHint;
        } else {
            try {
                await navigator.clipboard.writeText(text);
                button.textContent = 'Đã copy';
            } catch {
                const dialog = document.getElementById('copyFallback');
                const field = dialog.querySelector('textarea');
                field.value = text;
                dialog.onclose = () => field.value = '';
                dialog.showModal();
                field.select();
            }
        }
        clearTimeout(reset);
        reset = setTimeout(() => button.textContent = label, 2500);
    });
}

export {
    setupInlineCodeCopy
};
