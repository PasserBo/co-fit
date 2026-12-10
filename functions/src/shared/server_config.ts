/**
 * 读 Remote Config 服务端模板里的一个字符串参数,带缓存。
 * 读失败用默认值:业务不能因配置挂掉。
 */
import { getRemoteConfig } from 'firebase-admin/remote-config';
import { logger } from 'firebase-functions';

const CACHE_MS = 5 * 60_000;

/**
 * 返回一个加载函数:每 5 分钟最多读一次模板,把参数 [key] 的字符串交给 [parse]。
 * [parse] 必须自己处理空串与坏数据(返回默认值),不能抛。
 */
export function serverConfigLoader<T>(key: string, parse: (raw: string) => T): () => Promise<T> {
  let cached: { value: T; loadedAt: number } | null = null;
  return async () => {
    const now = Date.now();
    if (cached && now - cached.loadedAt < CACHE_MS) {
      return cached.value;
    }
    let value: T;
    try {
      const template = await getRemoteConfig().getServerTemplate({ defaultConfig: { [key]: '' } });
      value = parse(template.evaluate().getString(key));
    } catch (e) {
      logger.warn(`server config ${key} unavailable, using defaults`, e);
      value = parse('');
    }
    cached = { value, loadedAt: now };
    return value;
  };
}
