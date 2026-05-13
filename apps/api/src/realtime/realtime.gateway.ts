import { Logger } from '@nestjs/common';
import { OnGatewayConnection, OnGatewayDisconnect, SubscribeMessage, WebSocketGateway, WebSocketServer } from '@nestjs/websockets';
import { Server, Socket } from 'socket.io';

@WebSocketGateway({ cors: { origin: '*' }, namespace: '/realtime' })
export class RealtimeGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server!: Server;

  private readonly logger = new Logger(RealtimeGateway.name);

  handleConnection(client: Socket) {
    this.logger.log(`socket connected ${client.id}`);
  }

  handleDisconnect(client: Socket) {
    this.logger.log(`socket disconnected ${client.id}`);
  }

  @SubscribeMessage('ride:join')
  handleJoinRide(client: Socket, payload: { rideId: string }) {
    client.join(`ride:${payload.rideId}`);
    return { ok: true };
  }

  @SubscribeMessage('driver:location:update')
  handleDriverLocation(_client: Socket, payload: { rideId: string; lat: number; lng: number }) {
    this.server.to(`ride:${payload.rideId}`).emit('driver:location:updated', payload);
    return { ok: true };
  }

  emitRideEvent(rideId: string, event: string, payload: unknown) {
    this.server.to(`ride:${rideId}`).emit(event, payload);
  }
}
