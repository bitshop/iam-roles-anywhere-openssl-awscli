#!/bin/bash

export AWS_EC2_METADATA_SERVICE_ENDPOINT=http://localhost:9911/
aws sts get-caller-identity
