import { Module } from '@nestjs/common';
import { KeyClaimsController } from './key-claims.controller';
import { KeyClaimsService } from './key-claims.service';

@Module({
  controllers: [KeyClaimsController],
  providers: [KeyClaimsService],
})
export class KeyClaimsModule {}