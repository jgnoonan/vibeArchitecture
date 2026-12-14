# Fixtures for reliability.yaml.
import httpx
import requests


def calls(url, kwargs):
    # ruleid: va-http-call-without-timeout-py
    requests.get(url)
    # ruleid: va-http-call-without-timeout-py
    requests.post(url, json={"a": 1})
    # ok: va-http-call-without-timeout-py
    requests.get(url, timeout=(3.05, 10))
    # ok: va-http-call-without-timeout-py
    requests.get(url, **kwargs)
    # ruleid: va-http-client-timeout-disabled
    httpx.Client(timeout=None)
    # ok: va-http-client-timeout-disabled
    httpx.Client(timeout=10.0)


def session_calls(url, kwargs):
    s = requests.Session()
    # ruleid: va-http-call-without-timeout-py
    s.get(url)
    # ok: va-http-call-without-timeout-py
    s.get(url, timeout=5)
    # ok: va-http-call-without-timeout-py
    s.post(url, **kwargs)
    with requests.Session() as http:
        # ruleid: va-http-call-without-timeout-py
        http.post(url, json={})
    cache = {}
    # ok: va-http-call-without-timeout-py
    cache.get(url)
