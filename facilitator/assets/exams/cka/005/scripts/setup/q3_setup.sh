#!/bin/bash
set -e
kubectl delete namespace access-lab --ignore-not-found=true --wait=true
kubectl create namespace access-lab
kubectl create serviceaccount observer -n access-lab
kubectl create role pod-reader --verb=get --resource=pods -n access-lab
kubectl create rolebinding pod-reader-binding --role=pod-reader --serviceaccount=access-lab:observer -n access-lab
