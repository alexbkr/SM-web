const socketProtocol = window.location.protocol === 'https:' ? 'wss://' : 'ws://';
const socket = new WebSocket(socketProtocol + window.location.host + '/ws');
