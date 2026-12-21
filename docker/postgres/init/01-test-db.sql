-- Integration tests run against their own database so they never wipe local data.
CREATE DATABASE app_test OWNER app;
