# Runbook: 502 Bad Gateway
1. Test each hop: load balancer, Nginx, API container.
2. Read /var/log/nginx/error.log; "Connection refused" means the API is not listening.
3. Start the container. HAProxy retries safe requests on the other server.
