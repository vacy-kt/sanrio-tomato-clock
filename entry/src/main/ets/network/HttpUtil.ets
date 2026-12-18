// entry/src/main/ets/network/HttpUtil.ets

import http from '@ohos.net.http';
import { LocalUtil } from '../store/LocalUtil';
import { ApiResponse } from '../model/ApiTypes';

export class HttpHeader {
  'Content-Type': string = 'application/json; charset=UTF-8';
  'Accept': string = 'application/json';
  'User-Agent': string = 'PomoDork-App/1.0';
  'Authorization': string = '';
}

export class HttpOptions {
  url: string = '';
  method: http.RequestMethod = http.RequestMethod.GET;
  header: HttpHeader = new HttpHeader();
  extraData: string = '';
  timeout: number = 10000;
}

export class HttpResponse<T> {
  httpCode: number = 0;
  response: ApiResponse<T> = new ApiResponse<T>();
}

interface JsonCodeMsg {
  code: number;
  msg: string;
}

interface JsonApiResponse<T> extends JsonCodeMsg {
  data: T;
}

const BASE_URL: string = 'http://172.24.55.205:8086';
const TOKEN_KEY: string = 'auth_token';

export function setToken(token: string): void {
  LocalUtil.setString(TOKEN_KEY, token);
}

export function getToken(): string {
  return LocalUtil.getString(TOKEN_KEY, '');
}

export function clearToken(): void {
  LocalUtil.remove(TOKEN_KEY);
}

function buildHeaders(): HttpHeader {
  const header: HttpHeader = new HttpHeader();
  header.Authorization = getToken();
  return header;
}

function parseResponse<T>(resultStr: string): ApiResponse<T> {
  const response: ApiResponse<T> = new ApiResponse<T>();

  if (typeof resultStr !== 'string') {
    response.code = -1;
    response.msg = '返回数据不是字符串';
    return response;
  }

  try {
    const jsonObjStr = JSON.stringify(JSON.parse(resultStr));
    const hasCode = jsonObjStr.indexOf('"code":') !== -1;
    const hasMsg = jsonObjStr.indexOf('"msg":') !== -1;
    const hasData = jsonObjStr.indexOf('"data":') !== -1;

    if (hasCode) {
      const codeMatch = jsonObjStr.match(/"code":\s*(-?\d+)/);
      const codeVal = codeMatch ? parseInt(codeMatch[1]) : -1;
      response.code = isNaN(codeVal) ? -1 : codeVal;

      if (hasMsg) {
        const msgMatch = jsonObjStr.match(/"msg":\s*"([^"]*)"/);
        response.msg = msgMatch ? msgMatch[1] : '未知错误';
      } else {
        response.msg = '未知错误';
      }

      if (hasData) {
        const dataStart = jsonObjStr.indexOf('"data":');
        if (dataStart !== -1) {
          const dataPart = jsonObjStr.substring(dataStart + 7);
          const dataMatch = dataPart.match(/^(\s*\{[\s\S]*?\}\s*|\s*\[.*?\]\s*)/);
          if (dataMatch) {
            try {
              response.data = JSON.parse(dataMatch[1]) as T;
            } catch {
              response.data = null;
            }
          } else {
            response.data = null;
          }
        } else {
          response.data = null;
        }
      } else {
        response.data = null;
      }
    } else {
      response.code = 0;
      response.msg = '';
      try {
        response.data = JSON.parse(resultStr) as T;
      } catch {
        response.data = null;
      }
    }
  } catch (e) {
    response.code = -1;
    response.msg = '数据解析失败';
  }

  return response;
}

function handleResponse<T>(resp: http.HttpResponse): HttpResponse<T> {
  const result: HttpResponse<T> = new HttpResponse<T>();
  result.httpCode = resp.responseCode ?? 0;

  if (typeof resp.result === 'string' && resp.result.length > 0) {
    result.response = parseResponse<T>(resp.result);
  } else {
    result.response = new ApiResponse<T>();
    result.response.code = -1;
    result.response.msg = '服务器返回为空';
  }

  return result;
}

function createFailResponse<T>(httpCode: number, msg: string): HttpResponse<T> {
  const response: ApiResponse<T> = new ApiResponse<T>();
  response.code = -1;
  response.msg = msg;

  const result: HttpResponse<T> = new HttpResponse<T>();
  result.httpCode = httpCode;
  result.response = response;

  return result;
}

export function request<T>(opts: HttpOptions): Promise<HttpResponse<T>> {
  return new Promise<HttpResponse<T>>((resolve, reject) => {
    const httpRequest: http.HttpRequest = http.createHttp();
    let fullUrl: string = opts.url;

    if (!opts.url.startsWith('http')) {
      fullUrl = BASE_URL + opts.url;
    }

    const requestOptions: http.HttpRequestOptions = {
      method: opts.method,
      header: opts.header,
      extraData: opts.extraData,
      connectTimeout: opts.timeout,
      readTimeout: opts.timeout
    };

    httpRequest.request(
      fullUrl,
      requestOptions,
      (err: Error | null, data: http.HttpResponse) => {
        try {
          httpRequest.destroy();
        } catch (e) {
          // ignore
        }

        if (err !== null && err !== undefined) {
          const msg: string = err.message ?? '网络异常，请检查网络连接';
          console.error('HttpUtil error: ' + msg);
          reject(createFailResponse<T>(-1, msg));
          return;
        }

        resolve(handleResponse<T>(data));
      }
    );
  });
}

export function httpGet<T>(url: string, queryMap: Map<string, string> | null): Promise<HttpResponse<T>> {
  let full: string = url;

  if (queryMap !== null && queryMap.size > 0) {
    const qs: string[] = [];
    queryMap.forEach((value: string, key: string) => {
      qs.push(key + '=' + encodeURIComponent(value));
    });
    if (qs.length > 0) {
      full = full + ((url.indexOf('?') >= 0) ? '&' : '?') + qs.join('&');
    }
  }

  const opts: HttpOptions = new HttpOptions();
  opts.url = full;
  opts.method = http.RequestMethod.GET;
  opts.header = buildHeaders();
  return request<T>(opts);
}

export function httpPost<T>(url: string, body: string): Promise<HttpResponse<T>> {
  const opts: HttpOptions = new HttpOptions();
  opts.url = url;
  opts.method = http.RequestMethod.POST;
  opts.header = buildHeaders();
  opts.extraData = body;
  return request<T>(opts);
}

export function httpPut<T>(url: string, body: string): Promise<HttpResponse<T>> {
  const opts: HttpOptions = new HttpOptions();
  opts.url = url;
  opts.method = http.RequestMethod.PUT;
  opts.header = buildHeaders();
  opts.extraData = body;
  return request<T>(opts);
}

export function httpDelete<T>(url: string): Promise<HttpResponse<T>> {
  const opts: HttpOptions = new HttpOptions();
  opts.url = url;
  opts.method = http.RequestMethod.DELETE;
  opts.header = buildHeaders();
  opts.extraData = '{}';
  return request<T>(opts);
}
