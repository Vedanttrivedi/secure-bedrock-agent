terraform{
    backend "s3"{
        bucket="secure-agent-remote-backend1"
        key="remote-state/terraform.tfstate"
        region="us-east-1"
        use_lockfile = true
    }
}