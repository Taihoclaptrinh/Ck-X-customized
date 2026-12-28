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

export function setupPasteDialog(vncFrame, getTerminal) {
    const dialog = document.getElementById('pasteDialog');
    const field = document.getElementById('pasteText');
    const hint = document.getElementById('pasteHint');
    const send = document.getElementById('sendPaste');
    const desktop = document.getElementById('pasteVncBtn');
    let toDesktop;

    function open(useDesktop) {
        toDesktop = useDesktop;
        hint.textContent = toDesktop
            ? 'Sau khi gửi, nhấn Shift+Insert trong terminal của Desktop.'
            : 'Trong vi, nhấn i trước khi dán. Dòng mới có thể chạy lệnh ở shell.';
        send.textContent = toDesktop ? 'Gửi vào clipboard Desktop' : 'Dán vào Terminal';
        dialog.showModal();
    }

    desktop.onclick = () => open(true);
    document.getElementById('pasteTerminalBtn').onclick = () => open(false);
    document.getElementById('cancelPaste').onclick = () => dialog.close();
    dialog.onclose = () => field.value = '';
    dialog.querySelector('form').onsubmit = event => {
        event.preventDefault();
        if (toDesktop) {
            const doc = vncFrame.contentDocument;
            const clipboard = doc?.getElementById('noVNC_clipboard_text');
            if (!clipboard || !doc.documentElement.classList.contains('noVNC_connected')) {
                hint.textContent = 'Desktop chưa kết nối. Hãy thử lại khi kết nối xong.';
                return;
            }
            clipboard.value = field.value;
            clipboard.dispatchEvent(new Event('change'));
            dialog.close();
            doc.querySelector('canvas')?.focus();
            desktop.textContent = 'Nhấn Shift+Insert';
            setTimeout(() => desktop.textContent = 'Dán từ máy', 5000);
        } else {
            const terminal = getTerminal();
            if (!terminal) {
                hint.textContent = 'Terminal chưa sẵn sàng.';
                return;
            }
            terminal.paste(field.value);
            dialog.close();
            terminal.focus();
        }
    };
}

export {
    setupInlineCodeCopy
};
