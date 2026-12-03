import { Router } from 'express';
import { config } from '../config.js';

export const versionRouter = Router();

versionRouter.get('/version', (_req, res) => {
  res.json({
    version: config.appVersion,
    commit: config.gitSha,
  });
});