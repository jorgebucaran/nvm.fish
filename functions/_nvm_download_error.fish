function _nvm_download_error --description "Print why a download failed" --argument-names curl_status http_code
    if test -n "$http_code" && test $http_code -ge 400
        switch $http_code
            case 401
                echo "401 Unauthorized"
            case 403
                echo "403 Forbidden"
            case 404
                echo "404 Not Found"
            case 429
                echo "429 Too Many Requests"
            case 500
                echo "500 Internal Server Error"
            case 502
                echo "502 Bad Gateway"
            case 503
                echo "503 Service Unavailable"
            case 504
                echo "504 Gateway Timeout"
            case \*
                echo $http_code
        end
    else if test $curl_status -ne 0
        switch $curl_status
            case 5
                echo "cannot resolve proxy"
            case 6
                echo "cannot resolve host"
            case 7
                echo "cannot connect"
            case 18
                echo "download incomplete"
            case 23
                echo "cannot write file"
            case 28
                echo "timed out"
            case 35
                echo "TLS handshake failed"
            case 56
                echo "connection lost"
            case 60
                echo "certificate not trusted"
            case \*
                echo "curl error $curl_status"
        end
    end
end
